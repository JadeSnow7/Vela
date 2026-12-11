import assert from "node:assert/strict";
import { createHash, randomUUID } from "node:crypto";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import {
  arcSchema,
  parseArcPayload,
} from "../functions/arc-touchpoint/contract.ts";
import { chatJson, cost, primary } from "../functions/_shared/providers.ts";
import { api, cleanup, key, signup, status, table } from "./local_stack.mjs";

const admin = {
  session: status.SERVICE_ROLE_KEY,
  headers: { apikey: status.SERVICE_ROLE_KEY },
};
const rpc = (name, body, auth = admin, expected = 200) =>
  api(table("rpc/" + name), { ...auth, method: "POST", body, expected });
const patch = (path, body) =>
  api(table(path), { ...admin, method: "PATCH", expected: 204, body });
const names = [
  "reserve_arc_touchpoint",
  "commit_arc_touchpoint",
  "release_arc_touchpoint",
  "shelve_arc",
  "save_arc_feedback",
  "arc_beta_metrics",
];
const docker = (args, input) =>
  execFileSync("docker", ["exec", "-i", "supabase_db_Vela", ...args], {
    input,
    encoding: "utf8",
  });
const sql = (input, database = "postgres") =>
  docker([
    "psql",
    "-XAtq",
    "-v",
    "ON_ERROR_STOP=1",
    "-U",
    "supabase_admin",
    "-d",
    database,
  ], input).trim();

function upgrade() {
  const db = "vela_upgrade_" + randomUUID().replaceAll("-", "");
  const owner = randomUUID();
  sql("create database " + db + " template template0");
  try {
    // Use the installed Supabase Auth schema and real roles without copying users.
    sql(
      docker([
        "pg_dump",
        "-U",
        "supabase_admin",
        "-d",
        "postgres",
        "-s",
        "-n",
        "auth",
        "--no-owner",
        "--no-privileges",
      ]),
      db,
    );
    sql("create schema extensions", db);
    const migrate = (name) =>
      sql(
        readFileSync(
          new URL("../migrations/" + name + ".sql", import.meta.url),
          "utf8",
        ),
        db,
      );
    for (
      const name of [
        "20261208000001_initial_schema",
        "20261208000002_tarot_schema",
        "20261208000003_companion_report_schema",
        "20261208000004_billing_schema",
      ]
    ) migrate(name);
    sql(
      `insert into auth.users(id) values ('${owner}');
      insert into public.user_profiles(user_id,birth_year,birth_month,birth_day,birth_hour,birth_minute,birth_city_id,
        birth_city_zh_name,birth_city_en_name,birth_time_zone_id,birth_longitude,vision_90_days)
        values ('${owner}',1995,8,15,10,30,'beijing','北京','Beijing','Asia/Shanghai',116.4074,'Check my chart');
      insert into public.ai_usage_logs(user_id,feature,provider,model,status) values ('${owner}','journal_feedback','openai','gpt-6-luna','success');
      insert into public.user_entitlements(user_id,paid_credits) values ('${owner}',1);`,
      db,
    );
    migrate("20261211000001_v1_1_arc_and_optional_birth_time");
    assert.equal(
      sql("select birth_hour||':'||birth_minute from public.user_profiles", db),
      "10:30",
    );
    assert.equal(
      sql(
        "select count(*) from public.ai_usage_logs where arc_id is null and status='success'",
        db,
      ),
      "1",
    );
    assert.equal(
      sql("select paid_credits from public.user_entitlements", db),
      "1",
    );
    const metrics = JSON.parse(sql("select public.arc_beta_metrics()", db));
    assert.equal(metrics.t1_to_t2_rate, null);
    assert.equal(metrics.completion_rate, null);
    sql(
      `update public.user_profiles set birth_hour=null,birth_minute=null;
      do $$ begin
        begin update public.user_profiles set birth_minute=0; raise exception 'partial time accepted';
        exception when check_violation then null; end;
        begin update public.user_profiles set birth_hour=24,birth_minute=0; raise exception 'invalid hour accepted';
        exception when check_violation then null; end;
        begin update public.user_profiles set birth_hour=23,birth_minute=60; raise exception 'invalid minute accepted';
        exception when check_violation then null; end;
      end $$;`,
      db,
    );
    console.log(
      "PASS four populated historical migrations upgrade in isolated Postgres database",
    );
  } finally {
    sql("drop database " + db);
  }
}

const input =
  "I am comparing my available time with the time it takes to finish a sketch.";
const fingerprint = createHash("sha256").update(input).digest("hex");
const request = (owner, arc = randomUUID(), step = 1) => ({
  owner_id: owner,
  p_arc_id: arc,
  p_expected_step: step,
  p_request_id: randomUUID(),
  p_input_fingerprint: fingerprint,
  p_topic: "Making time to draw",
  p_self_context: null,
  p_time_zone_id: "America/New_York",
  p_require_entitlement: false,
});
const reserve = (r) => rpc("reserve_arc_touchpoint", r);
const commit = (
  owner,
  call,
  crisis = false,
  payload = {},
  usage = { input: 0, output: 0 },
) =>
  rpc("commit_arc_touchpoint", {
    owner_id: owner,
    p_call_id: call,
    p_user_input: input,
    p_context_snapshot: {},
    p_ai_payload: payload,
    p_crisis: crisis,
    p_input_tokens: usage.input,
    p_output_tokens: usage.output,
    p_estimated_cost_usd: cost(primary, usage),
  });
const release = (owner, call) =>
  rpc("release_arc_touchpoint", { owner_id: owner, p_call_id: call });
const shelve = (owner, arc) =>
  rpc("shelve_arc", { owner_id: owner, p_arc_id: arc });
const feedback = (owner, arc, value, note = null) =>
  rpc("save_arc_feedback", {
    owner_id: owner,
    p_arc_id: arc,
    p_feedback: value,
    p_note: note,
  });
const metrics = () => rpc("arc_beta_metrics", {});
const code = async (promise, expected) =>
  assert.equal((await promise).code, expected);
const recordPath = (tableName, id) => tableName + "?id=eq." + id;

function permissions() {
  // Check the real catalog for every verb and function, including PUBLIC grants inherited by both roles.
  for (const role of ["anon", "authenticated", "service_role"]) {
    for (const name of names) {
      assert.equal(
        sql(`select has_function_privilege('${role}',oid,'EXECUTE') from pg_proc
        where pronamespace='public'::regnamespace and proname='${name}'`),
        role === "service_role" ? "t" : "f",
      );
    }
    for (const name of ["reflection_arcs", "arc_touchpoints"]) {
      for (
        const verb of [
          "SELECT",
          "INSERT",
          "UPDATE",
          "DELETE",
          "TRUNCATE",
          "REFERENCES",
          "TRIGGER",
        ]
      ) {
        const allowed = role === "service_role" ||
          (role === "authenticated" && verb === "SELECT");
        assert.equal(
          sql(
            `select has_table_privilege('${role}','public.${name}','${verb}')`,
          ),
          allowed ? "t" : "f",
        );
      }
    }
  }
}

async function lifecycle(a, b) {
  const before = await metrics(), first = request(a.id), arc = first.p_arc_id;
  await code(
    reserve({ ...first, p_time_zone_id: "Invalid/Zone" }),
    "invalid_timezone",
  );
  await rpc("reserve_arc_touchpoint", first, { session: a.session }, 403);
  await rpc("arc_beta_metrics", {}, {}, 401);
  const pair = await Promise.all([reserve(first), reserve(first)]);
  assert.deepEqual(pair.map((x) => x.code).sort(), ["in_progress", "reserved"]);
  const hold = pair.find((x) => x.code === "reserved");
  assert.equal(hold.grant_source, "beta_free");
  await code(reserve(request(a.id)), "active_arc_exists");
  await code(
    reserve({ ...first, p_input_fingerprint: "different" }),
    "request_conflict",
  );
  await code(commit(b.id, hold.call_id), "inactive_call");
  await code(shelve(b.id, arc), "not_active");
  const t1 = await commit(a.id, hold.call_id);
  assert.equal(t1.arc.last_completed_step, 1);
  const replay = await reserve(first);
  assert.deepEqual(replay.touchpoint, t1.touchpoint);
  assert.deepEqual(replay.arc, t1.arc);
  for (const name of ["reflection_arcs", "arc_touchpoints"]) {
    const path = table(name + "?user_id=eq." + a.id);
    assert.equal((await api(path, { session: a.session })).length, 1);
    assert.deepEqual(await api(path, { session: b.session }), []);
    await api(path, { session: a.session, method: "DELETE", expected: 403 });
  }
  await code(reserve(request(b.id, arc, 2)), "not_found");
  await code(reserve(request(a.id, arc, 3)), "wrong_step");
  await code(feedback(a.id, arc, "lighter"), "not_completed");
  const second = request(a.id, arc, 2);
  // The client can move time zones; subsequent gates still use the T1 zone.
  second.p_time_zone_id = "Pacific/Auckland";
  const child = (await signup()).id;
  const foreignPoint = {
    arc_id: arc,
    user_id: child,
    step_number: 2,
    local_date: "2026-12-10",
    user_input: input,
  };
  await api(table("arc_touchpoints"), {
    ...admin,
    method: "POST",
    body: foreignPoint,
    expected: 409,
  });

  const gate = async (at, date, expected) => {
    await patch(recordPath("reflection_arcs", arc), {
      last_step_at: at,
      last_step_local_date: date,
    });
    const result = await reserve(second);
    assert.equal(result.code, "cooldown");
    assert.equal(Date.parse(result.next_eligible_at), Date.parse(expected));
  };
  await gate("2030-03-10T05:00:00Z", "2030-03-10", "2030-03-11T04:00:00Z"); // 23-hour date
  await gate("2030-11-03T04:00:00Z", "2030-11-03", "2030-11-04T05:00:00Z"); // 25-hour date
  await gate("2030-11-04T04:30:00Z", "2030-11-03", "2030-11-04T12:30:00Z"); // 8h dominates
  const rewind = (step, daysAgo) =>
    sql(`with stamp as (
    select ((now() at time zone 'America/New_York')::date - ${daysAgo} + time '12:00') at time zone 'America/New_York' as at
  ), parent as (
    update public.reflection_arcs set last_step_at=stamp.at,last_step_local_date=(stamp.at at time zone time_zone_id)::date
    from stamp where id='${arc}' returning last_step_at,last_step_local_date)
    update public.arc_touchpoints set created_at=last_step_at,local_date=last_step_local_date
    from parent where arc_id='${arc}' and step_number=${step}`);
  for (const [step, daysAgo] of [[2, 7], [3, 3], [4, 1]]) {
    rewind(step - 1, daysAgo);
    const r = await reserve(request(a.id, arc, step));
    assert.equal(r.code, "reserved");
    const result = await commit(a.id, r.call_id);
    assert.equal(result.arc.last_completed_step, step);
    assert.equal(result.arc.status, step === 4 ? "completed" : "active");
  }
  const skipped = await metrics();
  assert.equal(
    skipped.feedback_distribution.skipped,
    before.feedback_distribution.skipped + 1,
  );
  await code(feedback(b.id, arc, "clearer"), "not_completed");
  await code(feedback(a.id, arc, "clearer", "I have a plan."), "ok");
  await code(feedback(a.id, arc, "clearer", "I have a plan."), "ok");
  await code(feedback(a.id, arc, "lighter"), "feedback_conflict");
  await code(reserve(request(a.id, arc, 4)), "arc_closed");
  const after = await metrics();
  assert.ok(Number.isFinite(Date.parse(after.as_of)));
  for (
    const field of [
      "t1_completed_arcs",
      "t2_completed_arcs",
      "t4_completed_arcs",
      "eligible_for_t2_arcs",
    ]
  ) {
    assert.equal(after[field], before[field] + 1);
  }
  assert.equal(
    after.feedback_distribution.clearer,
    before.feedback_distribution.clearer + 1,
  );
  assert.equal(
    after.feedback_distribution.skipped,
    before.feedback_distribution.skipped,
  );
  for (const days of [3, 1, 0]) {
    assert.equal(
      after.skip_days_distribution[days],
      (before.skip_days_distribution[days] ?? 0) + 1,
    );
  }
  assert.ok(
    Math.abs(
      after.t1_to_t2_rate - after.t2_completed_arcs / after.t1_completed_arcs,
    ) < 1e-12,
  );
  assert.ok(
    Math.abs(
      after.completion_rate - after.t4_completed_arcs / after.t1_completed_arcs,
    ) < 1e-12,
  );
  console.log(
    "PASS RLS, concurrent reserve, replay, fixed zone/8h/DST, skipped days, T4, feedback and metrics",
  );
}

async function independentCooldowns(owner) {
  // Choose fixed IANA zones where both boundary cases are observable at this UTC hour.
  for (const [localHour, hoursAgo] of [[3, 6], [15, 9]]) {
    const zone = sql(
      `select name from pg_timezone_names where name like 'Etc/GMT%'
      and extract(hour from now() at time zone name)=${localHour} limit 1`,
    );
    assert.ok(zone);
    const r = { ...request(owner), p_time_zone_id: zone },
      first = await reserve(r);
    await code(commit(owner, first.call_id), "ok");
    const timing = JSON.parse(
      sql(`with t as (select now() - interval '${hoursAgo} hours' as at),
      old as (update public.reflection_arcs set last_step_at=t.at,last_step_local_date=(t.at at time zone time_zone_id)::date
      from t where id='${r.p_arc_id}' returning *)
      select json_build_object('day_changed',(now() at time zone time_zone_id)::date > last_step_local_date,
        'next', greatest(last_step_at + interval '8 hours',(last_step_local_date+1)::timestamp at time zone time_zone_id)) from old`),
    );
    assert.equal(timing.day_changed, hoursAgo < 8);
    const result = await reserve(request(owner, r.p_arc_id, 2));
    assert.equal(result.code, "cooldown");
    assert.equal(Date.parse(result.next_eligible_at), Date.parse(timing.next));
    await code(shelve(owner, r.p_arc_id), "ok");
  }
}

async function billing(user) {
  const ent = () => rpc("get_my_entitlements", {}, { session: user.session });
  const paid = () => ({ ...request(user.id), p_require_entitlement: true });
  const credits = async (n) => {
    const row = await ent();
    assert.equal(row.paid_credits, n);
    assert.equal(row.free_deep_readings_remaining, 3);
  };
  const r = paid();
  await code(reserve(r), "entitlement_required");
  await credits(0);
  const grant = (delta, expiry) =>
    rpc("apply_revenuecat_webhook", {
      p_event_id: randomUUID(),
      p_user_id: user.id,
      p_event_type: delta ? "NON_RENEWING_PURCHASE" : "INITIAL_PURCHASE",
      p_product_id: delta ? "vela_pack_5" : "vela_pro_monthly",
      p_credits_delta: delta,
      p_subscription_expires_at: expiry,
      p_clear_subscription: false,
      p_raw_payload: { environment: "SANDBOX" },
    });
  await grant(5, null);
  const hold = await reserve(r);
  assert.equal(hold.grant_source, "credit");
  await credits(4);
  await Promise.all([
    release(user.id, hold.call_id),
    release(user.id, hold.call_id),
  ]);
  await credits(5);
  await code(
    reserve({ ...r, p_input_fingerprint: "changed" }),
    "request_conflict",
  );
  const retry = await reserve(r);
  assert.notEqual(retry.call_id, hold.call_id);
  await patch(recordPath("ai_usage_logs", retry.call_id), {
    created_at: new Date(Date.now() - 11 * 60000).toISOString(),
  });
  const reclaimed = await reserve(r);
  assert.notEqual(reclaimed.call_id, retry.call_id);
  await credits(4);
  await code(commit(user.id, retry.call_id), "inactive_call");
  await code(shelve(user.id, r.p_arc_id), "ok");
  await credits(5);
  await code(commit(user.id, reclaimed.call_id), "inactive_call");
  await code(reserve(r), "arc_closed");

  const crisisRequest = paid(), crisisHold = await reserve(crisisRequest);
  const crisis = await commit(user.id, crisisHold.call_id, true);
  assert.equal(crisis.arc.status, "crisis_locked");
  assert.equal(crisis.arc.last_completed_step, 0);
  assert.equal(crisis.touchpoint.ai_payload, null);
  assert.equal(crisis.touchpoint.crisis_triggered, true);
  await code(reserve(crisisRequest), "replay");
  await credits(5);
  const purchase = paid(), bought = await reserve(purchase);
  await code(commit(user.id, bought.call_id), "ok");
  await credits(4);
  await code(shelve(user.id, purchase.p_arc_id), "ok");
  await grant(0, new Date(Date.now() + 86400000).toISOString());
  const sub = paid(), subscribed = await reserve(sub);
  assert.equal(subscribed.grant_source, "subscription");
  await code(commit(user.id, subscribed.call_id), "ok");
  await credits(4);
  console.log(
    "PASS local sandbox ledger: release/timeout/shelve/crisis refunds, subscription, successful purchase and tarot balance",
  );
}

async function limit(owner) {
  const r = request(owner);
  for (let i = 0; i < 10; i++) {
    const hold = await reserve(r);
    assert.equal(hold.code, "reserved");
    await release(owner, hold.call_id);
  }
  await code(reserve(r), "daily_limit");
  sql(
    `update public.ai_usage_logs set created_at=date_trunc('day',now(),'UTC')-interval '1 second'
       where user_id='${owner}' and feature='arc_touchpoint'`,
  );
  const hold = await reserve(r);
  assert.equal(hold.code, "reserved");
  await release(owner, hold.call_id);
  console.log("PASS UTC daily reservation limit rolls over at midnight");
}

async function live(owner) {
  const r = request(owner), hold = await reserve(r);
  assert.equal(hold.code, "reserved");
  const usage = { input: 0, output: 0 };
  const start = performance.now();
  try {
    const raw = await chatJson(
      primary,
      "Give a short grounded reflection and one question in English. Use no citations when none are supplied. Suggested action, if present, is at most 14 words.",
      input,
      key,
      usage,
      { schema: arcSchema },
    );
    const elapsed = Math.round(performance.now() - start);
    const payload = parseArcPayload(raw);
    assert.equal(payload.crisis_flag, false);
    assert.deepEqual(payload.citation_ids, []);
    assert.ok(usage.input > 0 && usage.output > 0 && usage.responseModel);
    const result = await commit(owner, hold.call_id, false, payload, usage);
    assert.deepEqual(result.touchpoint.ai_payload, payload);
    const [log] = await api(
      table(recordPath("ai_usage_logs", hold.call_id)),
      admin,
    );
    assert.equal(log.input_tokens, usage.input);
    assert.equal(log.output_tokens, usage.output);
    console.log(
      JSON.stringify({
        model: usage.responseModel,
        elapsed_ms: elapsed,
        input_tokens: usage.input,
        output_tokens: usage.output,
        schema_passed: true,
      }),
    );
  } catch (error) {
    await release(owner, hold.call_id);
    throw error;
  }
}

try {
  upgrade();
  permissions();
  const a = await signup(), b = await signup();
  await lifecycle(a, b);
  await independentCooldowns(a.id);
  await billing(b);
  await limit((await signup()).id);
  await live(a.id);
} finally {
  await cleanup();
}
