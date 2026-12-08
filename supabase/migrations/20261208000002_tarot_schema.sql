create table public.user_entitlements (
  user_id uuid primary key references auth.users on delete cascade,
  free_deep_readings_remaining int not null default 3 check (free_deep_readings_remaining >= 0),
  paid_credits int not null default 0 check (paid_credits >= 0),
  subscription_expires_at timestamptz,
  ad_reward_last_date text,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.tarot_readings (
  id uuid primary key, user_id uuid not null references auth.users on delete cascade,
  spread_type text not null check (spread_type in ('single','three')), question text not null default '',
  cards jsonb not null, deep_reading jsonb, cited_journal_ids uuid[] not null default '{}',
  crisis_triggered boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.tomorrow_actions (
  id uuid primary key, user_id uuid not null references auth.users on delete cascade,
  source_type text not null, source_id uuid, text text not null, done boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(user_id,source_type,source_id)
);
create index on public.tarot_readings(user_id,created_at);
alter table public.user_entitlements enable row level security;
alter table public.tarot_readings enable row level security;
alter table public.tomorrow_actions enable row level security;
revoke all on public.user_entitlements, public.tarot_readings, public.tomorrow_actions from public, anon, authenticated;
grant select on public.user_entitlements, public.tarot_readings to authenticated;
grant insert(id,user_id,spread_type,question,cards,created_at), delete on public.tarot_readings to authenticated;
grant update(question) on public.tarot_readings to authenticated;
grant select,insert,update,delete on public.tomorrow_actions to authenticated;
grant all on public.user_entitlements,public.tarot_readings,public.tomorrow_actions to service_role;
create policy own_entitlements on public.user_entitlements for select to authenticated using (user_id=(select auth.uid()));
create policy own_readings on public.tarot_readings to authenticated using (user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy own_actions on public.tomorrow_actions to authenticated using (user_id=(select auth.uid())) with check(user_id=(select auth.uid()));

create function public.get_my_entitlements() returns public.user_entitlements
language plpgsql security definer set search_path='' as $$
declare result public.user_entitlements;
begin
  insert into public.user_entitlements(user_id) values(auth.uid()) on conflict do nothing;
  select * into strict result from public.user_entitlements where user_id=auth.uid();
  return result;
end $$;
revoke all on function public.get_my_entitlements from public, anon;
grant execute on function public.get_my_entitlements to authenticated;

alter table public.ai_usage_logs add column grant_source text, add column reading_id uuid;
create unique index one_active_reading on public.ai_usage_logs(user_id,reading_id)
where feature='tarot_deep_reading' and status='running';

create function public.release_deep_reading_call(owner_id uuid,call_id uuid,grant_source text,final_status text)
returns void language plpgsql set search_path='' as $$
begin
  if final_status not in ('failed','crisis_refunded') then raise exception 'Invalid refund status'; end if;
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text,0));
  update public.ai_usage_logs l set status=final_status where l.id=call_id and l.user_id=owner_id
    and l.feature='tarot_deep_reading' and l.status='running' and l.grant_source=$3;
  if found then
    update public.user_entitlements set free_deep_readings_remaining=free_deep_readings_remaining+($3='free')::int,
      paid_credits=paid_credits+($3='credit')::int, updated_at=now() where user_id=owner_id;
  end if;
end $$;

create function public.reserve_deep_reading_call(owner_id uuid,daily_limit int,chat_provider text,chat_model text,requested_reading uuid default null)
returns jsonb language plpgsql set search_path='' as $$
declare e public.user_entitlements; call_id uuid; source text; abandoned record;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text,0));
  insert into public.user_entitlements(user_id) values(owner_id) on conflict do nothing;
  -- Recover reservations left behind when an Edge worker was terminated.
  for abandoned in select * from public.ai_usage_logs where user_id=owner_id and feature='tarot_deep_reading'
      and status='running' and created_at < now()-interval '10 minutes' loop
    perform public.release_deep_reading_call(owner_id,abandoned.id,abandoned.grant_source,'failed');
  end loop;
  select * into strict e from public.user_entitlements where user_id=owner_id;
  if exists(select from public.tarot_readings where id=requested_reading and user_id=owner_id and (deep_reading is not null or crisis_triggered)) then
    return jsonb_build_object('code','already_complete','entitlements',to_jsonb(e));
  end if;
  if exists(select from public.ai_usage_logs where user_id=owner_id and reading_id=requested_reading and status='running') then
    return jsonb_build_object('code','in_progress');
  end if;
  if (select count(*) from public.ai_usage_logs where user_id=owner_id and feature='tarot_deep_reading'
      and created_at>=date_trunc('day',now(),'UTC')) >= daily_limit then return jsonb_build_object('code','daily_limit'); end if;
  if e.subscription_expires_at>now() then source:='subscription';
  elsif e.free_deep_readings_remaining>0 then source:='free';
  elsif e.paid_credits>0 then source:='credit';
  else return jsonb_build_object('code','entitlement_required','entitlements',to_jsonb(e)); end if;
  update public.user_entitlements set free_deep_readings_remaining=free_deep_readings_remaining-(source='free')::int,
    paid_credits=paid_credits-(source='credit')::int, updated_at=now() where user_id=owner_id returning * into e;
  insert into public.ai_usage_logs(user_id,feature,provider,model,status,grant_source,reading_id)
    values(owner_id,'tarot_deep_reading',chat_provider,chat_model,'running',source,requested_reading) returning id into call_id;
  return jsonb_build_object('call_id',call_id,'grant_source',source,'entitlements',to_jsonb(e));
end $$;

-- Commit the reading and settlement together, including a model-initiated crisis refund.
create function public.finish_deep_reading(owner_id uuid, call_id uuid, spread text, question_text text,
    drawn_cards jsonb, result jsonb, citations uuid[], crisis boolean)
returns void language plpgsql set search_path='' as $$
declare active public.ai_usage_logs;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text,0));
  select * into strict active from public.ai_usage_logs where id=call_id and user_id=owner_id
    and feature='tarot_deep_reading' and status='running' for update;
  insert into public.tarot_readings(id,user_id,spread_type,question,cards,deep_reading,cited_journal_ids,crisis_triggered)
    values(active.reading_id,owner_id,spread,question_text,drawn_cards,result,citations,crisis)
    on conflict(id) do update set question=excluded.question,cards=excluded.cards,spread_type=excluded.spread_type,
      deep_reading=excluded.deep_reading,cited_journal_ids=excluded.cited_journal_ids,crisis_triggered=excluded.crisis_triggered,updated_at=now()
    where tarot_readings.user_id=owner_id;
  if not found then raise exception 'Reading unavailable'; end if;
  if crisis then perform public.release_deep_reading_call(owner_id,call_id,active.grant_source,'crisis_refunded');
  else update public.ai_usage_logs set status='success' where id=call_id; end if;
end $$;
revoke all on function public.reserve_deep_reading_call,public.release_deep_reading_call,public.finish_deep_reading from public,anon,authenticated;
grant execute on function public.reserve_deep_reading_call,public.release_deep_reading_call,public.finish_deep_reading to service_role;
