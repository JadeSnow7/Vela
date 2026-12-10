// Run against local Supabase with REVENUECAT_WEBHOOK_AUTH set to the serving function's secret.
import assert from "node:assert/strict";
import {
  api,
  cleanup,
  indexOriginal,
  key,
  signup,
  status,
  table,
  users,
} from "./local_stack.mjs";

const admin = {
  session: status.SERVICE_ROLE_KEY,
  headers: { apikey: status.SERVICE_ROLE_KEY },
};
const post = (path, body, auth = {}, expected = 200) =>
  api(path, { ...auth, method: "POST", body, expected });
const secret = key("REVENUECAT_WEBHOOK_AUTH");
const webhook = "/functions/v1/revenuecat-webhook";
const remove = "/functions/v1/delete-account";
const send = (event, auth = secret, expected = 200) =>
  post(
    webhook,
    { event },
    { headers: auth ? { Authorization: auth } : {} },
    expected,
  );

try {
  const { id: user_id, session } = await signup();
  const owner = { session };
  const event = (type, product_id, extra) => ({
    id: crypto.randomUUID(),
    app_user_id: user_id,
    type,
    product_id,
    ...extra,
  });
  await api(webhook, { expected: 405 });
  const pack = event("NON_RENEWING_PURCHASE", "vela_pack_15");
  await send(pack, "", 401);
  await send(pack, "incorrect", 401);
  await send({ ...pack, app_user_id: "invalid" }, secret, 400);
  await send({ ...pack, product_id: 15 }, secret, 400);
  await send({ ...pack, expiration_at_ms: "tomorrow" }, secret, 400);
  await send({ ...pack, id: "" }, secret, 400);
  assert.equal(
    (await send({ id: crypto.randomUUID(), type: "TEST" })).ok,
    true,
  );
  const pair = await Promise.all([send(pack), send(pack, "Bearer " + secret)]);
  assert.deepEqual(pair.map((r) => r.duplicate).sort(), [false, true]);
  assert.equal(pair.find((r) => !r.duplicate).entitlements.paid_credits, 15);
  const entitlements = () => post(table("rpc/get_my_entitlements"), {}, owner);
  assert.equal((await entitlements()).paid_credits, 15);
  const expires = Date.now() + 86400000;
  const subscription = (type, ms) =>
    event(type, "vela_pro_monthly", { expiration_at_ms: ms });
  await send(subscription("INITIAL_PURCHASE", expires));
  await send(subscription("CANCELLATION", expires));
  await send(subscription("EXPIRATION", expires - 1000));
  assert.equal(
    Date.parse((await entitlements()).subscription_expires_at),
    expires,
  );
  await send(subscription("EXPIRATION", expires));
  assert.equal((await entitlements()).subscription_expires_at, null);

  const playProduct = "vela_pro_monthly:monthly-base";
  const playPurchase = event("INITIAL_PURCHASE", playProduct, {
    expiration_at_ms: expires,
  });
  await send(playPurchase);
  assert.equal(
    Date.parse((await entitlements()).subscription_expires_at),
    expires,
  );
  assert.deepEqual(
    await api(
      table("billing_webhook_events?select=product_id&event_id=eq." + playPurchase.id),
      admin,
    ),
    [{ product_id: playProduct }],
  );
  const renewedUntil = expires + 86400000;
  await send(event("RENEWAL", playProduct, { expiration_at_ms: renewedUntil }));
  assert.equal(
    Date.parse((await entitlements()).subscription_expires_at),
    renewedUntil,
  );
  await send(
    event("EXPIRATION", playProduct, { expiration_at_ms: renewedUntil }),
  );
  assert.equal((await entitlements()).subscription_expires_at, null);
  await api(table("billing_webhook_events"), { ...owner, expected: 403 });
  await post(table("rpc/monthly_user_ai_costs"), {}, owner, 403);

  const add = (name, data) =>
    post(table(name), { ...data, user_id }, admin, 201);
  const usage = {
    feature: "journal",
    provider: "openai",
    model: "gpt-6-luna",
    status: "success",
  };
  for (const [date, tokens, cost] of [
    ["2026-01-01T00:00:00Z", 10, 0.00012],
    ["2026-01-31T23:59:59Z", 20, 0.00023],
    ["2026-02-01T00:00:00Z", 30, 0.001],
  ])
    await add("ai_usage_logs", {
      ...usage,
      created_at: date,
      input_tokens: tokens,
      output_tokens: 2,
      estimated_cost_usd: cost,
    });
  const costs = await post(
    table("rpc/monthly_user_ai_costs"),
    { p_month_start: "2026-01-01" },
    admin,
  );
  assert.deepEqual(
    costs.find((row) => row.user_id === user_id),
    {
      user_id,
      call_count: 2,
      total_input_tokens: 30,
      total_output_tokens: 4,
      total_cost_usd: 0.00035,
    },
  );
  const journal = crypto.randomUUID(),
    thread = crypto.randomUUID();
  await add("user_profiles", {
    birth_year: 1995,
    birth_month: 8,
    birth_day: 15,
    birth_hour: 10,
    birth_minute: 30,
    birth_city_id: "beijing",
    birth_city_zh_name: "北京",
    birth_city_en_name: "Beijing",
    birth_time_zone_id: "Asia/Shanghai",
    birth_longitude: 116.4074,
    vision_90_days: "Verify account controls",
  });
  await add("journal_entries", {
    id: journal,
    local_date_key: "2026-12-08",
    content:
      "I am checking how my exported journal and deletion controls work.",
  });
  await indexOriginal(user_id, journal);
  await add("tarot_readings", {
    id: crypto.randomUUID(),
    spread_type: "single",
    cards: [{ cardId: "hermit", slot: "present", reversed: false }],
  });
  await add("tomorrow_actions", {
    id: crypto.randomUUID(),
    source_type: "manual",
    text: "Review my data export",
  });
  await add("followup_threads", {
    id: thread,
    target_type: "journal",
    target_id: journal,
    grant_source: "free_journal",
  });
  await add("followup_messages", {
    thread_id: thread,
    turn_number: 1,
    role: "user",
    content: "Which records are in my export?",
  });
  await add("weekly_reports", {
    week_start_date: "2026-12-02",
    week_end_date: "2026-12-08",
    summary: "Checked deletion",
    next_week_action: "Verify device cleanup",
  });
  const tables = [
    "user_profiles",
    "journal_entries",
    "memory_chunks",
    "ai_usage_logs",
    "user_entitlements",
    "tarot_readings",
    "tomorrow_actions",
    "followup_threads",
    "followup_messages",
    "weekly_reports",
    "billing_webhook_events",
  ];
  const records = (name) =>
    api(table(name + "?select=user_id&user_id=eq." + user_id), admin);
  for (const name of tables) assert.ok((await records(name)).length > 0, name);
  await api(remove, { ...owner, expected: 405 });
  await post(remove, { confirm: true }, {}, 401);
  await post(remove, {}, owner, 400);
  assert.deepEqual(await post(remove, { confirm: true }, owner), {
    deleted: true,
  });
  users.splice(users.indexOf(user_id), 1);
  await api("/auth/v1/admin/users/" + user_id, { ...admin, expected: 404 });
  for (const name of tables) assert.deepEqual(await records(name), [], name);
  console.log(
    "Passed billing authorization, concurrent replay, subscription ordering, UTC cost aggregation and permanent deletion of Auth and all 11 populated business tables.",
  );
} finally {
  await cleanup();
}
