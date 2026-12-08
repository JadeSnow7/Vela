alter table public.user_entitlements add column free_journal_followups_remaining int
  not null default 1 check (free_journal_followups_remaining >= 0);

create table public.followup_threads (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  target_type text not null check (target_type in ('journal','tarot')), target_id uuid not null,
  turns_used int not null default 0 check (turns_used between 0 and 5),
  max_turns int not null default 5 check (max_turns between 3 and 5),
  crisis_locked boolean not null default false,
  grant_source text not null check (grant_source in ('tarot_included','subscription','free_journal')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(user_id,target_type,target_id)
);
create table public.followup_messages (
  id uuid primary key default gen_random_uuid(), thread_id uuid not null references public.followup_threads on delete cascade,
  user_id uuid not null references auth.users on delete cascade, turn_number int not null check (turn_number between 1 and 5),
  role text not null check(role in ('user','assistant')), content text not null, suggested_action text,
  crisis_triggered boolean not null default false, created_at timestamptz not null default now()
);
create index on public.followup_messages(thread_id,turn_number);
create table public.weekly_reports (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users on delete cascade,
  week_start_date text not null, week_end_date text not null, journal_days int not null default 0,
  journal_count int not null default 0, tarot_count int not null default 0, limited_material boolean not null default false,
  summary text not null, changes jsonb not null default '[]', next_week_action text not null,
  refresh_count int not null default 1 check(refresh_count >= 1),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique(user_id,week_start_date)
);

alter table public.followup_threads enable row level security;
alter table public.followup_messages enable row level security;
alter table public.weekly_reports enable row level security;
create policy own_thread on public.followup_threads for select to authenticated using(user_id=(select auth.uid()));
create policy own_message on public.followup_messages for select to authenticated using(user_id=(select auth.uid()));
create policy own_report on public.weekly_reports for select to authenticated using(user_id=(select auth.uid()));
revoke all on public.followup_threads,public.followup_messages,public.weekly_reports from public,anon,authenticated;
grant select on public.followup_threads,public.followup_messages,public.weekly_reports to authenticated;
grant all on public.followup_threads,public.followup_messages,public.weekly_reports to service_role;

alter table public.ai_usage_logs add column thread_id uuid, add column new_thread boolean,
  add column week_start text;
create unique index active_followup on public.ai_usage_logs(thread_id) where feature='followup_chat' and status='running';
create unique index active_report on public.ai_usage_logs(user_id,week_start) where feature='weekly_report' and status='running';

create function public.release_followup_turn(owner_id uuid,call_id uuid) returns void
language plpgsql set search_path='' as $$
declare hold public.ai_usage_logs;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text,0));
  update public.ai_usage_logs set status='failed' where id=call_id and user_id=owner_id
    and feature='followup_chat' and status='running' returning * into hold;
  if hold.new_thread then
    delete from public.followup_threads where id=hold.thread_id and turns_used=0 and not crisis_locked;
    if found and hold.grant_source='free_journal' then
      update public.user_entitlements set free_journal_followups_remaining=free_journal_followups_remaining+1,
        updated_at=now() where user_id=owner_id;
    end if;
  end if;
end $$;

create function public.reserve_followup_turn(owner_id uuid,target_type text,target_id uuid,daily_limit int,
    chat_provider text,chat_model text,crisis_message text default null) returns jsonb
language plpgsql set search_path='' as $$
declare t public.followup_threads; e public.user_entitlements; source text; call_id uuid; fresh boolean; stale uuid;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text,0));
  insert into public.user_entitlements(user_id) values(owner_id) on conflict do nothing;
  for stale in select id from public.ai_usage_logs where user_id=owner_id and feature='followup_chat'
    and status='running' and created_at<now()-interval '10 minutes' loop
    perform public.release_followup_turn(owner_id,stale);
  end loop;
  if not (($2='journal' and exists(select from public.journal_entries where id=$3 and user_id=owner_id and not crisis_triggered))
    or ($2='tarot' and exists(select from public.tarot_readings where id=$3 and user_id=owner_id and not crisis_triggered and deep_reading is not null)))
    then return jsonb_build_object('code','target_unavailable'); end if;
  select * into t from public.followup_threads f where f.user_id=owner_id and f.target_type=$2 and f.target_id=$3;
  fresh:=not found;
  select * into strict e from public.user_entitlements where user_id=owner_id;
  if t.crisis_locked then return jsonb_build_object('code','crisis_locked','thread',to_jsonb(t)); end if;
  if crisis_message is null then
    if t.turns_used>=t.max_turns then return jsonb_build_object('code','turn_limit_reached'); end if;
    if exists(select from public.ai_usage_logs where thread_id=t.id and status='running') then return jsonb_build_object('code','in_progress'); end if;
    if (select count(*) from public.ai_usage_logs where user_id=owner_id and feature='followup_chat'
      and created_at>=date_trunc('day',now(),'UTC'))>=daily_limit then return jsonb_build_object('code','daily_limit'); end if;
  end if;
  if fresh then
    if $2='tarot' then source:='tarot_included';
    elsif e.subscription_expires_at>now() then source:='subscription';
    elsif crisis_message is not null then source:='free_journal';
    elsif e.free_journal_followups_remaining>0 then
      source:='free_journal';
      update public.user_entitlements set free_journal_followups_remaining=free_journal_followups_remaining-1,
        updated_at=now() where user_id=owner_id;
    else return jsonb_build_object('code','entitlement_required','entitlements',to_jsonb(e)); end if;
    insert into public.followup_threads(user_id,target_type,target_id,grant_source) values(owner_id,$2,$3,source) returning * into t;
  end if;
  if crisis_message is not null then
    -- A safety lock also cancels an in-flight answer and returns its first-use grant.
    update public.ai_usage_logs set status='crisis_refunded' where thread_id=t.id and status='running'
      returning id into call_id;
    if call_id is not null and t.turns_used=0 and t.grant_source='free_journal' then
      update public.user_entitlements set free_journal_followups_remaining=free_journal_followups_remaining+1,updated_at=now() where user_id=owner_id;
    end if;
    update public.followup_threads set crisis_locked=true,updated_at=now() where id=t.id returning * into t;
    insert into public.followup_messages(thread_id,user_id,turn_number,role,content,crisis_triggered)
      values(t.id,owner_id,least(t.turns_used+1,t.max_turns),'user',crisis_message,true);
  else
    insert into public.ai_usage_logs(user_id,feature,provider,model,status,grant_source,thread_id,new_thread)
      values(owner_id,'followup_chat',chat_provider,chat_model,'running',t.grant_source,t.id,fresh) returning id into call_id;
  end if;
  return jsonb_build_object('call_id',call_id,'thread',to_jsonb(t),'created_new_thread',fresh,'grant_source',t.grant_source);
end $$;

create function public.commit_followup_turn(owner_id uuid,call_id uuid,question text,reply text,suggested_action text,crisis boolean)
returns void language plpgsql set search_path='' as $$
declare h public.ai_usage_logs; t public.followup_threads; n int;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text,0));
  select * into strict h from public.ai_usage_logs where user_id=owner_id and id=call_id and feature='followup_chat' and status='running' for update;
  select * into strict t from public.followup_threads where id=h.thread_id and not crisis_locked;
  n:=t.turns_used+1;
  insert into public.followup_messages(thread_id,user_id,turn_number,role,content,crisis_triggered)
    values(t.id,owner_id,n,'user',question,crisis);
  if crisis then
    if h.new_thread and h.grant_source='free_journal' then
      update public.user_entitlements set free_journal_followups_remaining=free_journal_followups_remaining+1,updated_at=now() where user_id=owner_id;
    end if;
  else
    insert into public.followup_messages(thread_id,user_id,turn_number,role,content,suggested_action)
      values(t.id,owner_id,n,'assistant',reply,$5);
  end if;
  update public.followup_threads set turns_used=case when crisis then turns_used else n end,crisis_locked=crisis,updated_at=now() where id=t.id;
  update public.ai_usage_logs set status=case when crisis then 'crisis_refunded' else 'success' end where id=call_id;
end $$;

create function public.reserve_weekly_report_call(owner_id uuid,week_start text,max_refreshes int,daily_limit int,
    chat_provider text,chat_model text,force_refresh boolean default true) returns jsonb
language plpgsql set search_path='' as $$
declare report public.weekly_reports; call_id uuid;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text,0));
  update public.ai_usage_logs set status='failed' where user_id=owner_id and feature='weekly_report' and status='running' and created_at<now()-interval '10 minutes';
  select * into report from public.weekly_reports where user_id=owner_id and week_start_date=$2;
  if found and not force_refresh then return jsonb_build_object('report',to_jsonb(report)); end if;
  if report.refresh_count>=max_refreshes then return jsonb_build_object('code','refresh_limit'); end if;
  if exists(select from public.ai_usage_logs l where user_id=owner_id and l.week_start=$2 and feature='weekly_report' and status='running') then return jsonb_build_object('code','in_progress'); end if;
  if (select count(*) from public.ai_usage_logs where user_id=owner_id and feature='weekly_report' and created_at>=date_trunc('day',now(),'UTC'))>=daily_limit then return jsonb_build_object('code','daily_limit'); end if;
  insert into public.ai_usage_logs(user_id,feature,provider,model,status,week_start)
    values(owner_id,'weekly_report',chat_provider,chat_model,'running',$2) returning id into call_id;
  return jsonb_build_object('call_id',call_id);
end $$;

create function public.save_weekly_report(owner_id uuid,call_id uuid,week_end text,days int,journals int,tarots int,
    report_summary text,report_changes jsonb,next_action text,memory_summary text,embedding_value extensions.vector(1536))
returns public.weekly_reports language plpgsql set search_path='' as $$
declare h public.ai_usage_logs; r public.weekly_reports;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text,0));
  update public.ai_usage_logs set status='success' where user_id=owner_id and id=call_id and feature='weekly_report' and status='running' returning * into strict h;
  insert into public.weekly_reports(user_id,week_start_date,week_end_date,journal_days,journal_count,tarot_count,limited_material,summary,changes,next_week_action)
    values(owner_id,h.week_start,week_end,days,journals,tarots,days<3,report_summary,report_changes,next_action)
    on conflict(user_id,week_start_date) do update set journal_days=excluded.journal_days,journal_count=excluded.journal_count,
    tarot_count=excluded.tarot_count,limited_material=excluded.limited_material,summary=excluded.summary,changes=excluded.changes,
    next_week_action=excluded.next_week_action,refresh_count=weekly_reports.refresh_count+1,updated_at=now() returning * into r;
  insert into public.memory_chunks(user_id,source_type,source_id,summary,embedding)
    values(owner_id,'weekly_report',h.week_start,memory_summary,embedding_value)
    on conflict(user_id,source_type,source_id) do update set summary=excluded.summary,embedding=excluded.embedding;
  return r;
end $$;

create function public.release_weekly_report_call(owner_id uuid,call_id uuid) returns void
language sql set search_path='' as $$
  update public.ai_usage_logs set status='failed' where user_id=owner_id and id=call_id and feature='weekly_report' and status='running';
$$;
revoke all on function public.reserve_followup_turn,public.commit_followup_turn,public.release_followup_turn,
  public.reserve_weekly_report_call,public.save_weekly_report,public.release_weekly_report_call from public,anon,authenticated;
grant execute on function public.reserve_followup_turn,public.commit_followup_turn,public.release_followup_turn,
  public.reserve_weekly_report_call,public.save_weekly_report,public.release_weekly_report_call to service_role;
