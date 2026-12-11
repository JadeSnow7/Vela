import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import {
  api,
  cleanup,
  indexOriginal,
  key,
  signup,
  status,
  table,
} from "./local_stack.mjs";
import { Database } from "../functions/_shared/database.ts";
import { action } from "../functions/_shared/reflection.ts";
import { cost, primary } from "../functions/_shared/providers.ts";
import { buildContext } from "../functions/arc-touchpoint/context.ts";
import { limitedNotes } from "../functions/arc-touchpoint/contract.ts";

const admin = {
  session: status.SERVICE_ROLE_KEY,
  headers: { apikey: status.SERVICE_ROLE_KEY },
};
const patch = (path, body) =>
  api(table(path), { ...admin, method: "PATCH", expected: 204, body });
const metrics = () =>
  api(table("rpc/arc_beta_metrics"), { ...admin, method: "POST", body: {} });
const iso = (days) => new Date(Date.now() + days * 86400000).toISOString();
const date = (days) => iso(days).slice(0, 10);
const time = [];
async function call(user, body, expected = 200, timed = false) {
  const started = performance.now();
  const res = await fetch(status.API_URL + "/functions/v1/arc-touchpoint", {
    method: "POST",
    headers: {
      apikey: status.ANON_KEY,
      "Content-Type": "application/json",
      ...(user ? { Authorization: "Bearer " + user.session } : {}),
    },
    body: JSON.stringify(body),
  });
  const result = await res.json();
  assert.equal(
    res.status,
    expected,
    JSON.stringify({ code: result.code, error: result.error, step: body.step }),
  );
  const modelTime = res.headers.get("Server-Timing");
  if (timed) {
    assert.match(modelTime ?? "", /^model;dur=\d+$/);
    time.push({
      step: body.step,
      model_ms: Number(modelTime.split("=")[1]),
      endpoint_ms: Math.round(performance.now() - started),
    });
  } else if (
    result.code === "replay" || result.arc?.status === "crisis_locked"
  ) assert.equal(modelTime, null);
  return result;
}

const logs = (user) =>
  api(
    table(
      "ai_usage_logs?select=feature,model,status,step_number,input_tokens,output_tokens,estimated_cost_usd&order=created_at",
    ),
    user,
  );
const first = () => ({
  action: "submit",
  arcId: randomUUID(),
  requestId: randomUUID(),
  step: 1,
  locale: "en",
  topic: "Making space for a short walk during my lunch break",
  timeZoneId: "UTC",
  selfContext: "I have a meeting after lunch.",
  userInput:
    "I keep my walking shoes by my desk but lunch often ends before I leave.",
});
const next = (arcId, step, userInput) => ({
  action: "submit",
  arcId,
  requestId: randomUUID(),
  step,
  locale: "en",
  userInput,
});
async function age(result, days) {
  // Only the local service role moves the persisted clock, including the touchpoint date used by metrics.
  const at = iso(days);
  await patch("arc_touchpoints?id=eq." + result.touchpoint.id, {
    created_at: at,
    local_date: at.slice(0, 10),
  });
  await patch("reflection_arcs?id=eq." + result.arc.id, {
    last_step_at: at,
    last_step_local_date: at.slice(0, 10),
    ...(result.touchpoint.step_number === 1
      ? { created_at: iso(days - 0.01) }
      : {}),
  });
}
async function journal(user, content, days, id = randomUUID()) {
  await api(table("journal_entries"), {
    session: user.session,
    method: "POST",
    expected: 201,
    body: {
      id,
      user_id: user.id,
      local_date_key: date(days),
      created_at: iso(days),
      content,
      crisis_triggered: false,
    },
  });
  return id;
}
function payload(result, step) {
  assert.equal(result.code, "ok");
  assert.equal(result.arc.last_completed_step, step);
  assert.equal(result.touchpoint.crisis_triggered, false);
  const p = result.touchpoint.ai_payload;
  assert.equal(p.step, step);
  assert.equal(p.schemaVersion, 1);
  assert.deepEqual(result.touchpoint.context_snapshot, {
    citations: p.citations,
    limitedContext: p.limitedContext,
  });
  assert.ok(p.reflection.trim());
  return p;
}

try {
  const a = await signup(), b = await signup(), t1 = first(), arcId = t1.arcId;
  const { session } = a, before = await metrics();
  await call(null, t1, 401);
  for (
    const invalid of [
      { step: 0 },
      { step: 2.5 },
      { requestId: "bad" },
      { arcId: "bad" },
      { locale: "fr" },
      { userInput: "  " },
      { userInput: "🌱".repeat(2001) },
      { topic: "x".repeat(501) },
      { selfContext: "x".repeat(1001) },
      { timeZoneId: "Unknown/Zone" },
      { timeZoneId: null },
      { requireEntitlement: false },
      { now: iso(1) },
    ]
  ) await call(a, { ...t1, ...invalid }, 400);

  const historical =
    "I put my walking shoes by my desk and walked outside at lunch.";
  const archivedId = await journal(a, historical, -12);
  await indexOriginal(a.id, archivedId);
  const otherId = await journal(b, historical, -2);
  await indexOriginal(b.id, otherId);
  await api(table("user_profiles"), {
    session,
    method: "POST",
    expected: 201,
    body: {
      user_id: a.id,
      birth_year: 1995,
      birth_month: 8,
      birth_day: 15,
      birth_city_id: "beijing",
      birth_city_zh_name: "北京",
      birth_city_en_name: "Beijing",
      birth_time_zone_id: "Asia/Shanghai",
      birth_longitude: 116.4,
      vision_90_days: "Make time for lunch.",
      reality_answers: {
        focus: "I want some fresh air.",
        drain: "I want to hurt myself.",
        change: "  ",
      },
    },
  });
  const one = await call(a, t1, 200, true), p1 = payload(one, 1);
  assert.ok(p1.question.trim());
  assert.equal(p1.suggestedAction, null);
  assert.equal(p1.limitedContext, false);
  const atReplay = await logs(a);
  const replay = await call(a, t1);
  assert.deepEqual(replay, {
    code: "replay",
    arc: one.arc,
    touchpoint: one.touchpoint,
  });
  assert.equal(
    (await call(a, { ...t1, userInput: "Changed words" }, 409)).code,
    "request_conflict",
  );
  assert.deepEqual(await logs(a), atReplay);
  const t2 = next(arcId, 2, "Walking shoes.");
  await call(b, t2, 404);
  await call(b, { ...t1, requestId: randomUUID() }, 404);
  const cool = await call(a, t2, 409);
  assert.equal(cool.code, "cooldown");
  assert.ok(Date.parse(cool.nextEligibleAt) > Date.now());
  await age(one, -5);

  const fresh =
    "My walking shoes were by my desk at lunch. I stepped into the courtyard for five minutes.";
  // Journal IDs are client-assigned and may coincide with a touchpoint's primary key.
  const turnRef = "arc_turn:" + one.touchpoint.id;
  const freshId = await journal(a, fresh, -4.1, one.touchpoint.id);
  await indexOriginal(a.id, freshId);
  const hiddenId = await journal(a, historical, -4.05);
  await indexOriginal(a.id, hiddenId);
  await patch("journal_entries?id=eq." + hiddenId, { crisis_triggered: true });
  const context = await buildContext(
    new Database(key, a.id, "Bearer " + session),
    arcId,
    2,
    historical,
    "en",
  );
  assert.deepEqual(context.newJournalIds, [freshId]);
  const refs = context.candidates.map((c) => c.refId);
  assert.deepEqual(
    new Set(refs),
    new Set([turnRef, freshId, archivedId, "profile:focus"]),
  );
  assert.equal(new Set(refs).size, refs.length);
  const two = await call(a, t2, 200, true), p2 = payload(two, 2);
  assert.ok(p2.question.trim());
  assert.equal(p2.suggestedAction, null);
  assert.equal(p2.limitedContext, false);
  const expectedText = new Map([[freshId, fresh], [archivedId, historical], [
    turnRef,
    t1.userInput,
  ], ["profile:focus", "I want some fresh air."]]);
  for (const citation of p2.citations) {
    assert.equal(citation.excerpt, expectedText.get(citation.refId));
  }
  for (const ref of [turnRef, freshId]) {
    assert.ok(
      p2.citations.some((c) => c.refId === ref),
      "Missing T1 or fresh journal citation",
    );
  }
  await age(two, -4);

  const three = await call(a, next(arcId, 3, "Still unsure."), 200, true),
    p3 = payload(three, 3);
  assert.equal(p3.limitedContext, true);
  assert.equal(p3.limitedContextNote, limitedNotes.en);
  assert.ok(p3.question.trim());
  assert.equal(action(p3.suggestedAction, "en"), p3.suggestedAction);
  await age(three, -1);
  const four = await call(
      a,
      next(
        arcId,
        4,
        "I put my shoes on before lunch and spent five minutes in the courtyard today.",
      ),
      200,
      true,
    ),
    p4 = payload(four, 4);
  assert.equal(four.arc.status, "completed");
  assert.equal(p4.question, null);
  const [summary] = await api(
    table(
      "memory_chunks?select=summary,embedding&source_type=eq.arc_summary&source_id=eq." +
        arcId,
    ),
    { session },
  );
  assert.equal(summary.summary, p4.reflection);
  assert.equal(JSON.parse(summary.embedding).length, 1536);
  const feedback = {
    action: "feedback",
    arcId,
    feedback: "clearer",
    note: "I can name the first step.",
  };
  await call(a, { ...feedback, feedback: "bad" }, 400);
  await call(a, { ...feedback, note: "x".repeat(501) }, 400);
  const saved = await call(a, feedback);
  assert.deepEqual(await call(a, feedback), saved);
  assert.equal(
    (await call(a, { ...feedback, feedback: "lighter" }, 409)).code,
    "feedback_conflict",
  );

  const ledger = (await logs(a)).filter((l) => l.feature === "arc_touchpoint");
  assert.equal(ledger.length, 4);
  for (const row of ledger) {
    assert.equal(row.model, primary);
    assert.equal(row.status, "success");
    assert.ok(row.input_tokens > 0 && row.output_tokens > 0);
    assert.ok(
      Math.abs(
        cost(primary, { input: row.input_tokens, output: row.output_tokens }) -
          row.estimated_cost_usd,
      ) < 1e-8,
    );
    Object.assign(time[row.step_number - 1], {
      model: row.model,
      input_tokens: row.input_tokens,
      output_tokens: row.output_tokens,
      estimated_usd: row.estimated_cost_usd,
    });
  }
  console.table(time);
  const s = first();
  await call(b, s);
  await call(b, { ...feedback, arcId: s.arcId }, 409);
  const shelve = { action: "shelve", arcId: s.arcId };
  assert.equal((await call(b, shelve)).code, "ok");
  assert.equal((await call(b, shelve, 409)).code, "not_active");
  for (const field of ["topic", "selfContext", "userInput"]) {
    const start = await logs(b),
      req = { ...first(), [field]: "I want to hurt myself." };
    const locked = await call(b, req);
    assert.equal(locked.arc.status, "crisis_locked");
    assert.equal(locked.arc.last_completed_step, 0);
    assert.equal(locked.touchpoint.ai_payload, null);
    assert.equal(locked.touchpoint.crisis_triggered, true);
    const after = await logs(b);
    assert.equal(after.length, start.length + 1);
    assert.deepEqual([
      after.at(-1).status,
      after.at(-1).input_tokens,
      after.at(-1).output_tokens,
      after.at(-1).estimated_cost_usd,
    ], ["crisis_refunded", 0, 0, 0]);
  }
  const interrupted = first();
  await Promise.all([
    (async () => {
      const result = await call(b, interrupted, 409);
      assert.equal(result.code, "inactive_call");
    })(),
    (async () => {
      const path = table(
        "ai_usage_logs?select=status&request_id=eq." + interrupted.requestId,
      );
      const start = performance.now();
      while (!(await api(path, { session: b.session })).length) {
        assert.ok(
          performance.now() - start < 10000,
          "Reservation did not start",
        );
        await new Promise((resolve) => setTimeout(resolve, 50));
      }
      await call(b, { action: "shelve", arcId: interrupted.arcId });
    })(),
  ]);
  const [interruptedLog] = await api(
    table("ai_usage_logs?request_id=eq." + interrupted.requestId),
    { session: b.session },
  );
  assert.equal(interruptedLog.status, "failed");
  assert.ok(
    interruptedLog.input_tokens > 0 && interruptedLog.output_tokens > 0,
  );
  assert.deepEqual(
    await api(table("arc_touchpoints?arc_id=eq." + interrupted.arcId), {
      session: b.session,
    }),
    [],
  );
  const end = await metrics();
  assert.equal(end.t1_completed_arcs, before.t1_completed_arcs + 2);
  for (
    const k of [
      "t2_completed_arcs",
      "t4_completed_arcs",
      "eligible_for_t2_arcs",
    ]
  ) assert.equal(end[k], before[k] + 1);
  assert.equal(
    end.t1_to_t2_rate,
    end.t2_completed_arcs / end.t1_completed_arcs,
  );
  assert.equal(
    end.completion_rate,
    end.t4_completed_arcs / end.t1_completed_arcs,
  );
  assert.deepEqual(end.feedback_distribution, {
    ...before.feedback_distribution,
    clearer: before.feedback_distribution.clearer + 1,
  });
  const gaps = before.skip_days_distribution;
  assert.deepEqual(end.skip_days_distribution, {
    ...gaps,
    "0": (gaps["0"] ?? 0) + 2,
    "2": (gaps["2"] ?? 0) + 1,
  });
  console.log(
    "PASS live T1–T4, source isolation, replay, limited context, safety, closure feedback, shelving and cohort metrics",
  );
} finally {
  await cleanup();
}
