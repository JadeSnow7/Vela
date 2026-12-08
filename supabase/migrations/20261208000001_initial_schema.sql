create extension if not exists vector with schema extensions;

create table public.user_profiles (
  user_id uuid primary key references auth.users on delete cascade,
  birth_year int not null, birth_month int not null, birth_day int not null,
  birth_hour int not null, birth_minute int not null,
  birth_city_id text not null, birth_city_zh_name text not null,
  birth_city_en_name text not null, birth_time_zone_id text not null,
  birth_longitude double precision not null,
  reality_answers jsonb not null default '{}', vision_90_days text not null,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.journal_entries (
  id uuid primary key, user_id uuid not null references auth.users on delete cascade,
  local_date_key text not null, content text not null, moods text[] not null default '{}',
  crisis_triggered boolean not null default false, affirmation text, micro_action text,
  micro_action_done boolean not null default false, extracted_memory jsonb,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index on public.journal_entries (user_id, local_date_key);

create table public.memory_chunks (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users on delete cascade,
  source_type text not null, source_id text not null, summary text not null,
  embedding extensions.vector(1536) not null, created_at timestamptz not null default now(),
  unique (user_id, source_type, source_id)
);
create index on public.memory_chunks using hnsw (embedding extensions.vector_cosine_ops);

create table public.ai_usage_logs (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users on delete cascade,
  feature text not null, provider text not null, model text not null,
  input_tokens int not null default 0, output_tokens int not null default 0,
  estimated_cost_usd numeric(12,8) not null default 0,
  status text not null, created_at timestamptz not null default now()
);
create index on public.ai_usage_logs (user_id, feature, created_at);

alter table public.user_profiles enable row level security;
alter table public.journal_entries enable row level security;
alter table public.memory_chunks enable row level security;
alter table public.ai_usage_logs enable row level security;
revoke all on public.user_profiles, public.journal_entries, public.memory_chunks, public.ai_usage_logs from public, anon, authenticated;
grant select, insert, update, delete on public.user_profiles, public.journal_entries to authenticated;
grant select on public.memory_chunks, public.ai_usage_logs to authenticated;
grant all on public.user_profiles, public.journal_entries, public.memory_chunks, public.ai_usage_logs to service_role;

create policy own_profile on public.user_profiles to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own_journals on public.journal_entries to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own_memory on public.memory_chunks for select to authenticated using (user_id = (select auth.uid()));
create policy own_usage on public.ai_usage_logs for select to authenticated using (user_id = (select auth.uid()));

create function public.match_memory_chunks(query_embedding extensions.vector(1536), match_count int default 5)
returns table(id uuid, source_type text, source_id text, summary text, similarity double precision)
language sql stable security invoker set search_path = public, extensions as $$
  select m.id, m.source_type, m.source_id, m.summary, 1 - (m.embedding <=> query_embedding)
  from public.memory_chunks m where m.user_id = (select auth.uid())
  order by m.embedding <=> query_embedding limit greatest(0, match_count)
$$;
revoke all on function public.match_memory_chunks from public, anon;
grant execute on function public.match_memory_chunks to authenticated;

-- Reserve before calling a provider so concurrent requests cannot spend the same last slot.
create function public.reserve_journal_call(owner_id uuid, daily_limit int, chat_provider text, chat_model text)
returns uuid language plpgsql set search_path = '' as $$
declare call_id uuid;
begin
  perform pg_advisory_xact_lock(hashtextextended(owner_id::text, 0));
  if (select count(*) from public.ai_usage_logs
      where user_id = owner_id and feature = 'journal_feedback'
      and created_at >= date_trunc('day', now(), 'UTC')
      and (status = 'success' or (status = 'running' and created_at > now() - interval '5 minutes'))) >= daily_limit
  then return null; end if;
  insert into public.ai_usage_logs(user_id, feature, provider, model, status)
  values(owner_id, 'journal_feedback', chat_provider, chat_model, 'running') returning id into call_id;
  return call_id;
end $$;
revoke all on function public.reserve_journal_call from public, anon, authenticated;
grant execute on function public.reserve_journal_call to service_role;

-- Keep extracted memory and its searchable representation in one transaction.
create function public.save_journal_memory(owner_id uuid, entry_id uuid, memory jsonb, embedding_value extensions.vector(1536))
returns void language plpgsql set search_path = '' as $$
begin
  if memory is null then
    delete from public.memory_chunks where user_id = owner_id and source_type = 'journal' and source_id = entry_id::text;
  else
    insert into public.memory_chunks(user_id, source_type, source_id, summary, embedding)
    values(owner_id, 'journal', entry_id::text, memory->>'summary', embedding_value)
    on conflict(user_id, source_type, source_id) do update set summary = excluded.summary, embedding = excluded.embedding;
  end if;
  update public.journal_entries set extracted_memory = memory, updated_at = now()
  where user_id = owner_id and id = entry_id;
end $$;
revoke all on function public.save_journal_memory from public, anon, authenticated;
grant execute on function public.save_journal_memory to service_role;
