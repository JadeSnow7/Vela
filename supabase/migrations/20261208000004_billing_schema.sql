create table public.billing_webhook_events (
  event_id text primary key,
  user_id uuid references auth.users on delete cascade,
  event_type text not null,
  product_id text,
  credits_delta int not null default 0,
  subscription_expires_at timestamptz,
  raw_payload jsonb not null,
  processed_at timestamptz not null default now()
);
alter table public.billing_webhook_events enable row level security;
revoke all on public.billing_webhook_events from public, anon, authenticated;
grant all on public.billing_webhook_events to service_role;

create function public.apply_revenuecat_webhook(
  p_event_id text, p_user_id uuid, p_event_type text, p_product_id text,
  p_credits_delta int, p_subscription_expires_at timestamptz,
  p_clear_subscription boolean, p_raw_payload jsonb
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  e public.user_entitlements;
begin
  perform pg_advisory_xact_lock(hashtextextended(p_user_id::text, 0));
  perform 1 from auth.users where id = p_user_id for key share;
  if not found then return jsonb_build_object('error', 'user_not_found'); end if;

  insert into public.billing_webhook_events
    (event_id, user_id, event_type, product_id, credits_delta, subscription_expires_at, raw_payload)
  values (p_event_id, p_user_id, p_event_type, p_product_id, p_credits_delta, p_subscription_expires_at, p_raw_payload)
  on conflict (event_id) do nothing;
  if not found then return jsonb_build_object('duplicate', true); end if;

  insert into public.user_entitlements (user_id) values (p_user_id) on conflict do nothing;
  update public.user_entitlements set
    paid_credits = paid_credits + greatest(p_credits_delta, 0),
    subscription_expires_at = case
      -- A delayed expiration from an older period must preserve a later renewal.
      when p_clear_subscription and subscription_expires_at <= coalesce(p_subscription_expires_at, now()) then null
      when p_clear_subscription then subscription_expires_at
      else greatest(subscription_expires_at, p_subscription_expires_at)
    end,
    updated_at = now()
  where user_id = p_user_id returning * into e;
  return jsonb_build_object('duplicate', false, 'entitlements', to_jsonb(e));
end;
$$;
revoke all on function public.apply_revenuecat_webhook from public, anon, authenticated;
grant execute on function public.apply_revenuecat_webhook to service_role;

create function public.monthly_user_ai_costs(
  p_month_start date default date_trunc('month', now() at time zone 'UTC')::date
) returns table(user_id uuid, call_count bigint, total_input_tokens bigint,
  total_output_tokens bigint, total_cost_usd numeric)
language sql stable set search_path = '' as $$
  select l.user_id, count(*), sum(l.input_tokens), sum(l.output_tokens), sum(l.estimated_cost_usd)
  from public.ai_usage_logs l
  where l.created_at >= (date_trunc('month', p_month_start::timestamp) at time zone 'UTC')
    and l.created_at < ((date_trunc('month', p_month_start::timestamp) + interval '1 month') at time zone 'UTC')
  group by l.user_id
$$;
revoke all on function public.monthly_user_ai_costs from public, anon, authenticated;
grant execute on function public.monthly_user_ai_costs to service_role;
