alter table public.user_profiles
  alter column birth_hour drop not null, alter column birth_minute drop not null,
  add check ((birth_hour is null) = (birth_minute is null)),
  add check (birth_hour between 0 and 23 and birth_minute between 0 and 59);

create table public.reflection_arcs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  topic text not null check (char_length(btrim(topic)) between 1 and 500),
  self_context text check (char_length(self_context) <= 1000),
  time_zone_id text not null,
  status text not null check (status in ('active','completed','shelved','crisis_locked')),
  last_completed_step int not null default 0 check (last_completed_step between 0 and 4),
  last_step_local_date date,
  last_step_at timestamptz,
  grant_source text not null default 'beta_free' check (grant_source in ('beta_free','free_trial','subscription','credit')),
  closure_feedback text check (closure_feedback in ('clearer','lighter','still_thinking','not_helpful')),
  closure_note text check (char_length(closure_note) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  closed_at timestamptz,
  unique (id, user_id),
  check ((last_completed_step = 0) = (last_step_local_date is null)),
  check ((last_completed_step = 0) = (last_step_at is null)),
  check ((status = 'active') = (closed_at is null)),
  check (status <> 'active' or last_completed_step <= 3),
  check (status <> 'completed' or last_completed_step = 4),
  check (status = 'completed' or (closure_feedback is null and closure_note is null))
);
create unique index one_active_arc on public.reflection_arcs(user_id) where status = 'active';

create table public.arc_touchpoints (
  id uuid primary key default gen_random_uuid(),
  arc_id uuid not null,
  user_id uuid not null references auth.users on delete cascade,
  step_number int not null check (step_number between 1 and 4),
  local_date date not null,
  user_input text not null check (char_length(btrim(user_input)) between 1 and 2000),
  context_snapshot jsonb not null default '{}',
  ai_payload jsonb,
  crisis_triggered boolean not null default false,
  created_at timestamptz not null default now(),
  foreign key (arc_id, user_id) references public.reflection_arcs(id, user_id) on delete cascade,
  unique (arc_id, step_number)
);
create index on public.arc_touchpoints(user_id, created_at desc);

alter table public.ai_usage_logs
  add column arc_id uuid, add column step_number int, add column request_id uuid, add column input_fingerprint text,
  add foreign key (arc_id, user_id) references public.reflection_arcs(id, user_id) on delete cascade,
  add check (feature <> 'arc_touchpoint' or (
    arc_id is not null and step_number is not null and step_number between 1 and 4
    and request_id is not null and nullif(btrim(input_fingerprint),'') is not null));
create unique index one_active_arc_call on public.ai_usage_logs(arc_id)
  where feature = 'arc_touchpoint' and status = 'running';
create unique index one_arc_request on public.ai_usage_logs(user_id, arc_id, step_number, request_id)
  where feature = 'arc_touchpoint' and status in ('running','success','crisis_refunded');

alter table public.reflection_arcs enable row level security;
alter table public.arc_touchpoints enable row level security;
revoke all on public.reflection_arcs, public.arc_touchpoints from public, anon, authenticated;
grant select on public.reflection_arcs, public.arc_touchpoints to authenticated;
grant all on public.reflection_arcs, public.arc_touchpoints to service_role;
create policy own_arcs on public.reflection_arcs for select to authenticated using (user_id = (select auth.uid()));
create policy own_touchpoints on public.arc_touchpoints for select to authenticated using (user_id = (select auth.uid()));

create function public.release_arc_touchpoint(owner_id uuid, p_call_id uuid)
returns jsonb language plpgsql set search_path = '' as $$
declare hold public.ai_usage_logs;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text, 0));
  update public.ai_usage_logs set status = 'failed'
    where user_id = owner_id and id = p_call_id and feature = 'arc_touchpoint' and status = 'running'
    returning * into hold;
  if hold.step_number = 1 and hold.grant_source = 'credit' then
    update public.user_entitlements set paid_credits = paid_credits + 1, updated_at = now()
      where user_id = owner_id;
  end if;
  return jsonb_build_object('code','ok');
end $$;

create function public.reserve_arc_touchpoint(owner_id uuid, p_arc_id uuid, p_expected_step int,
  p_request_id uuid, p_input_fingerprint text, p_topic text, p_self_context text, p_time_zone_id text,
  p_require_entitlement boolean)
returns jsonb language plpgsql set search_path = '' as $$
declare
  arc public.reflection_arcs;
  hold public.ai_usage_logs;
  ent public.user_entitlements;
  stale uuid;
  eligible_at timestamptz;
  midnight timestamp;
  boundary timestamptz;
  source text;
  point public.arc_touchpoints;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text, 0));
  if p_arc_id is null or p_expected_step is null or p_expected_step not between 1 and 4
     or p_require_entitlement is null or p_request_id is null or nullif(btrim(p_input_fingerprint),'') is null then
    return jsonb_build_object('code','invalid_request');
  end if;
  for stale in select id from public.ai_usage_logs where user_id = owner_id and feature = 'arc_touchpoint'
      and status = 'running' and created_at < now() - interval '10 minutes' loop
    perform public.release_arc_touchpoint(owner_id, stale);
  end loop;
  select * into hold from public.ai_usage_logs where user_id = owner_id and feature = 'arc_touchpoint'
    and request_id = p_request_id order by created_at desc limit 1;
  if found and (hold.arc_id <> p_arc_id or hold.step_number <> p_expected_step
      or hold.input_fingerprint <> p_input_fingerprint) then
    return jsonb_build_object('code','request_conflict');
  end if;
  select * into arc from public.reflection_arcs where id = p_arc_id and user_id = owner_id;
  if hold.status in ('success','crisis_refunded') then
    select * into strict point from public.arc_touchpoints where arc_id = p_arc_id and step_number = p_expected_step;
    return jsonb_build_object('code','replay','arc',to_jsonb(arc),'touchpoint',to_jsonb(point),'call_id',hold.id);
  end if;
  if arc.id is not null and arc.status <> 'active' then return jsonb_build_object('code','arc_closed'); end if;
  if arc.id is null and p_expected_step <> 1 then return jsonb_build_object('code','not_found'); end if;
  if coalesce(arc.last_completed_step,0) + 1 <> p_expected_step then return jsonb_build_object('code','wrong_step'); end if;
  if exists (select from public.ai_usage_logs where arc_id = p_arc_id and user_id = owner_id
      and feature = 'arc_touchpoint' and status = 'running') then
    return jsonb_build_object('code','in_progress');
  end if;
  if arc.id is null then
    if exists (select from public.reflection_arcs where user_id = owner_id and status = 'active') then
      return jsonb_build_object('code','active_arc_exists');
    end if;
    if not exists (select from pg_catalog.pg_timezone_names where name = p_time_zone_id) then
      return jsonb_build_object('code','invalid_timezone');
    end if;
  end if;
  if p_expected_step > 1 then
    midnight := (arc.last_step_local_date + 1)::timestamp;
    -- Some zones repeat midnight. The instant after the preceding civil day
    -- selects the first occurrence, while AT TIME ZONE alone selects the last.
    boundary := ((midnight - interval '1 microsecond') at time zone arc.time_zone_id) + interval '1 microsecond';
    eligible_at := greatest(least(boundary, midnight at time zone arc.time_zone_id), arc.last_step_at + interval '8 hours');
    if (now() at time zone arc.time_zone_id)::date <= arc.last_step_local_date or now() < arc.last_step_at + interval '8 hours' then
      return jsonb_build_object('code','cooldown','next_eligible_at',eligible_at);
    end if;
  end if;
  if (select count(*) from public.ai_usage_logs where user_id = owner_id and feature = 'arc_touchpoint'
      and created_at >= date_trunc('day', now(), 'UTC')) >= 10 then
    return jsonb_build_object('code','daily_limit');
  end if;

  source := coalesce(arc.grant_source,'beta_free');
  if p_expected_step = 1 then
    source := 'beta_free';
    if p_require_entitlement then
      select * into ent from public.user_entitlements where user_id = owner_id for update;
      if ent.subscription_expires_at > now() then source := 'subscription';
      elsif ent.paid_credits > 0 then source := 'credit';
      else return jsonb_build_object('code','entitlement_required');
      end if;
    end if;
    if arc.id is null then
      insert into public.reflection_arcs(id,user_id,topic,self_context,time_zone_id,status,grant_source)
        values (p_arc_id, owner_id, p_topic, p_self_context, p_time_zone_id, 'active', source)
        on conflict (id) do nothing returning * into arc;
      if not found then return jsonb_build_object('code','arc_unavailable'); end if;
    else
      update public.reflection_arcs set grant_source = source, updated_at = now() where id = arc.id;
    end if;
    if source = 'credit' then
      update public.user_entitlements set paid_credits = paid_credits - 1, updated_at = now() where user_id = owner_id;
    end if;
  end if;
  insert into public.ai_usage_logs(user_id,feature,provider,model,status,grant_source,arc_id,step_number,request_id,input_fingerprint)
    values (owner_id,'arc_touchpoint','openai','gpt-6-luna','running',source,p_arc_id,p_expected_step,p_request_id,p_input_fingerprint)
    returning * into hold;
  return jsonb_build_object('code','reserved','call_id',hold.id,'grant_source',source);
end $$;

create function public.commit_arc_touchpoint(owner_id uuid, p_call_id uuid, p_user_input text,
  p_context_snapshot jsonb, p_ai_payload jsonb, p_crisis boolean, p_input_tokens int, p_output_tokens int,
  p_estimated_cost_usd numeric)
returns jsonb language plpgsql set search_path = '' as $$
declare hold public.ai_usage_logs; arc public.reflection_arcs; point public.arc_touchpoints; today date;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text, 0));
  select * into hold from public.ai_usage_logs where id = p_call_id and user_id = owner_id
    and feature = 'arc_touchpoint' and status = 'running';
  if not found then return jsonb_build_object('code','inactive_call'); end if;
  select * into arc from public.reflection_arcs where id = hold.arc_id and user_id = owner_id
    and status = 'active' and last_completed_step = hold.step_number - 1;
  if not found then return jsonb_build_object('code','arc_changed'); end if;
  if p_crisis is null or (not p_crisis and p_ai_payload is null)
    or least(p_input_tokens,p_output_tokens,p_estimated_cost_usd) < 0 then raise exception 'Invalid Arc result'; end if;
  today := (now() at time zone arc.time_zone_id)::date;
  insert into public.arc_touchpoints(arc_id,user_id,step_number,local_date,user_input,context_snapshot,ai_payload,crisis_triggered)
    values (arc.id,owner_id,hold.step_number,today,p_user_input,p_context_snapshot,
            case when not p_crisis then p_ai_payload end,p_crisis) returning * into point;
  if p_crisis then
    update public.reflection_arcs set status = 'crisis_locked', closed_at = now(), updated_at = now()
      where id = arc.id returning * into arc;
    if hold.step_number = 1 and hold.grant_source = 'credit' then
      update public.user_entitlements set paid_credits = paid_credits + 1, updated_at = now() where user_id = owner_id;
    end if;
  else
    update public.reflection_arcs set last_completed_step = hold.step_number, last_step_local_date = today,
      last_step_at = now(), updated_at = now(), status = case when hold.step_number = 4 then 'completed' else 'active' end,
      closed_at = case when hold.step_number = 4 then now() end where id = arc.id returning * into arc;
  end if;
  update public.ai_usage_logs set status = case when p_crisis then 'crisis_refunded' else 'success' end,
    input_tokens = p_input_tokens, output_tokens = p_output_tokens, estimated_cost_usd = p_estimated_cost_usd where id = hold.id;
  return jsonb_build_object('code','ok','arc',to_jsonb(arc),'touchpoint',to_jsonb(point));
end $$;

create function public.shelve_arc(owner_id uuid, p_arc_id uuid)
returns jsonb language plpgsql set search_path = '' as $$
declare running_id uuid;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text, 0));
  update public.reflection_arcs set status = 'shelved', closed_at = now(), updated_at = now()
    where id = p_arc_id and user_id = owner_id and status = 'active';
  if not found then return jsonb_build_object('code','not_active'); end if;
  select id into running_id from public.ai_usage_logs where user_id = owner_id and arc_id = p_arc_id
    and feature = 'arc_touchpoint' and status = 'running';
  if found then perform public.release_arc_touchpoint(owner_id, running_id); end if;
  return jsonb_build_object('code','ok');
end $$;

create function public.save_arc_feedback(owner_id uuid, p_arc_id uuid, p_feedback text, p_note text)
returns jsonb language plpgsql set search_path = '' as $$
declare arc public.reflection_arcs;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text, 0));
  select * into arc from public.reflection_arcs where id = p_arc_id and user_id = owner_id and status = 'completed';
  if not found then return jsonb_build_object('code','not_completed'); end if;
  if arc.closure_feedback is not distinct from p_feedback and arc.closure_note is not distinct from p_note then
    return jsonb_build_object('code','ok');
  end if;
  if arc.closure_feedback is not null or arc.closure_note is not null then
    return jsonb_build_object('code','feedback_conflict');
  end if;
  update public.reflection_arcs set closure_feedback = p_feedback, closure_note = p_note, updated_at = now() where id = arc.id;
  return jsonb_build_object('code','ok');
end $$;

-- Gaps count intervening local dates between consecutive successful steps.
-- Feedback is measured only for completed arcs, where the question is shown.
create function public.arc_beta_metrics() returns jsonb language sql stable set search_path = '' as $$
  with cohort as (
    select a.*, t.created_at as first_at, t.local_date as first_date
    from public.reflection_arcs a join public.arc_touchpoints t on a.id = t.arc_id
    where t.step_number = 1 and not t.crisis_triggered
  ), totals as (
    select count(*) as t1, count(*) filter (where last_completed_step >= 2) as t2,
      count(*) filter (where last_completed_step = 4) as t4,
      count(*) filter (where (now() at time zone time_zone_id)::date > first_date and now() >= first_at + interval '8 hours') as eligible
    from cohort
  ), steps as (
    select t.local_date - lag(t.local_date) over (partition by t.arc_id order by t.step_number) - 1 as skipped
    from public.arc_touchpoints t join cohort c on c.id = t.arc_id where not t.crisis_triggered
  )
  select jsonb_build_object('as_of',now(),'t1_completed_arcs',t1,'t2_completed_arcs',t2,'t4_completed_arcs',t4,
    't1_to_t2_rate',t2::numeric/nullif(t1,0),'completion_rate',t4::numeric/nullif(t1,0),'eligible_for_t2_arcs',eligible,
    'feedback_distribution',(select jsonb_object_agg(label,n) from (
      select label,count(c.id) n from unnest(array['clearer','lighter','still_thinking','not_helpful','skipped']) label
      left join cohort c on c.status = 'completed' and coalesce(c.closure_feedback,'skipped') = label group by label
    ) feedback),
    'skip_days_distribution',coalesce((select jsonb_object_agg(skipped,n) from (
      select skipped,count(*) n from steps where skipped is not null group by skipped
    ) gaps),'{}'::jsonb)) from totals
$$;

revoke all on function public.reserve_arc_touchpoint, public.commit_arc_touchpoint, public.release_arc_touchpoint,
  public.shelve_arc, public.save_arc_feedback, public.arc_beta_metrics from public, anon, authenticated;
grant execute on function public.reserve_arc_touchpoint, public.commit_arc_touchpoint, public.release_arc_touchpoint,
  public.shelve_arc, public.save_arc_feedback, public.arc_beta_metrics to service_role;
