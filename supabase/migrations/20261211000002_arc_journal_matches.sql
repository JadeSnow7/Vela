-- Apply the source and safety filters before LIMIT so other memory types cannot
-- crowd the nearest journal entries out of the candidate set.
create function public.match_memory_chunks(query_embedding extensions.vector(1536), match_count int, journal_min_similarity double precision)
returns table(source_id text, similarity double precision)
language sql stable security invoker set search_path = public, extensions as $$
  select m.source_id, 1 - (m.embedding <=> query_embedding)
  from public.memory_chunks m
  join public.journal_entries j on j.user_id = m.user_id and j.id::text = m.source_id
  where m.user_id = (select auth.uid()) and m.source_type = 'journal'
    and not j.crisis_triggered and 1 - (m.embedding <=> query_embedding) >= journal_min_similarity
  order by m.embedding <=> query_embedding limit greatest(0, match_count)
$$;
revoke all on function public.match_memory_chunks(extensions.vector, int, double precision) from public, anon;
grant execute on function public.match_memory_chunks(extensions.vector, int, double precision) to authenticated;
