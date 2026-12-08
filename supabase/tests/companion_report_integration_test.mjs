import assert from "node:assert/strict";
import { api, cleanup, signup, status, table } from "./local_stack.mjs";
const admin = {
  session: status.SERVICE_ROLE_KEY,
  headers: { apikey: status.SERVICE_ROLE_KEY },
};
const post = (name, body, access, expected = 200) =>
  api(name, { ...access, method: "POST", body, expected });
const call = (name, body, access, expected) =>
  post("/functions/v1/" + name, body, access, expected);
const rpc = (name, body, expected) =>
  post(table("rpc/" + name), body, admin, expected);
const date = (offset) =>
  new Date(Date.now() + offset * 86400000).toISOString().slice(0, 10);
const week = { weekStartDate: date(-6), weekEndDate: date(0), locale: "en" };
const logs = (access) =>
  api(
    table(
      "ai_usage_logs?select=feature,model,input_tokens,output_tokens,estimated_cost_usd,status&order=created_at",
    ),
    access,
  );
async function checkReservations() {
  const account = await signup(),
    session = { session: account.session },
    owner = account.id;
  const target = crypto.randomUUID();
  await post(
    table("journal_entries"),
    {
      id: target,
      user_id: owner,
      local_date_key: date(0),
      content: "I am checking how the database releases a reserved follow-up.",
    },
    session,
    201,
  );
  const args = {
    owner_id: owner,
    target_type: "journal",
    target_id: target,
    daily_limit: 20,
    chat_provider: "google",
    chat_model: "gemini-3.6-flash",
  };
  await post(table("rpc/reserve_followup_turn"), args, session, 403);
  const ent = () => post(table("rpc/get_my_entitlements"), {}, session);
  assert.equal(
    (await rpc("reserve_followup_turn", { ...args, daily_limit: 0 })).code,
    "daily_limit",
  );
  const pair = await Promise.all([
    rpc("reserve_followup_turn", args),
    rpc("reserve_followup_turn", args),
  ]);
  assert.ok(pair.some((h) => h.code === "in_progress"));
  const call_id = pair.find((h) => h.call_id).call_id;
  assert.equal((await ent()).free_journal_followups_remaining, 0);
  await Promise.all(
    [0, 1].map(() =>
      rpc("release_followup_turn", { owner_id: owner, call_id }, 204)
    ),
  );
  assert.deepEqual(await api(table("followup_threads"), session), []);
  assert.equal((await ent()).free_journal_followups_remaining, 1);
  const held = await rpc("reserve_followup_turn", args);
  await rpc("commit_followup_turn", {
    owner_id: owner,
    call_id: held.call_id,
    question: "I want to hurt myself",
    reply: null,
    suggested_action: null,
    crisis: true,
  }, 204);
  assert.equal((await ent()).free_journal_followups_remaining, 1);
  assert.equal(
    (await rpc("reserve_followup_turn", args)).code,
    "crisis_locked",
  );
  const reportArgs = {
    owner_id: owner,
    week_start: week.weekStartDate,
    max_refreshes: 2,
    daily_limit: 20,
    chat_provider: "google",
    chat_model: "gemini-3.6-flash",
  };
  const hold = await rpc("reserve_weekly_report_call", reportArgs);
  assert.equal(
    (await rpc("reserve_weekly_report_call", reportArgs)).code,
    "in_progress",
  );
  await rpc("release_weekly_report_call", {
    owner_id: owner,
    call_id: hold.call_id,
  }, 204);
  assert.equal(
    (await rpc("reserve_weekly_report_call", { ...reportArgs, daily_limit: 1 }))
      .code,
    "daily_limit",
  );
  console.log(
    "PASS concurrent reservations, atomic refund, safety settlement, and daily limits",
  );
}

async function checkGeneration() {
  const a = await signup(), b = await signup();
  const owner = a.id,
    session = { session: a.session },
    other = { session: b.session };
  const report = (input = week, expected = 200) =>
    call("weekly-report", input, session, expected);
  await call("weekly-report", week, {}, 401);
  await call("followup-chat", {}, {}, 401);
  await call("followup-chat", { targetType: "other" }, session, 400);
  await report({ ...week, weekEndDate: date(-1) }, 400);
  assert.equal((await report()).empty, true);
  const ids = [crypto.randomUUID(), crypto.randomUUID()];
  const entries = [
    "I checked the existing journal and tarot schema before writing the report migration.",
    "I reset the local database and verified that the weekly report migration ran.",
  ];
  for (const [i, id] of ids.entries()) {
    await post(
      table("journal_entries"),
      { id, user_id: owner, local_date_key: date(i - 1), content: entries[i] },
      session,
      201,
    );
  }
  const generated = await report();
  const r = generated.report;
  assert.equal(r.limited_material, true);
  assert.equal(r.journal_count, 2);
  assert.equal(r.journal_days, 2);
  assert.equal(r.tarot_count, 0);
  assert.ok(r.changes.length);
  for (const change of r.changes) {
    assert.ok(change.citations.length);
    for (const citation of change.citations) {
      assert.equal(citation.excerpt, entries[ids.indexOf(citation.journalId)]);
    }
  }
  assert.ok(r.next_week_action.trim().split(/\s+/).length <= 14);
  const [memory] = await api(
    table("memory_chunks?source_type=eq.weekly_report"),
    session,
  );
  assert.equal(memory.source_id, week.weekStartDate);
  assert.equal(JSON.parse(memory.embedding).length, 1536);
  const before = await logs(session);
  assert.deepEqual(await report(), generated);
  assert.deepEqual(await logs(session), before);
  const input = {
    targetType: "journal",
    targetId: ids[0],
    message: "What is one small step I can take tomorrow to check my report?",
    locale: "en",
  };
  const follow = (v, expected) => call("followup-chat", v, session, expected);
  const ent = () => post(table("rpc/get_my_entitlements"), {}, session);
  assert.equal((await ent()).free_journal_followups_remaining, 1);
  await call("followup-chat", input, other, 404);
  const answer = await follow(input);
  assert.equal(answer.thread.grant_source, "free_journal");
  assert.equal(answer.thread.turns_used, 1);
  assert.equal(answer.entitlements.free_journal_followups_remaining, 0);
  assert.deepEqual(answer.messages.map((m) => m.role), ["user", "assistant"]);
  assert.ok(answer.messages[1].content.trim());
  if (answer.messages[1].suggested_action) {
    assert.ok(answer.messages[1].suggested_action.split(/\s+/).length <= 14);
  }
  assert.equal(
    (await follow({ ...input, targetId: ids[1] }, 402)).code,
    "entitlement_required",
  );
  for (
    const name of ["weekly_reports", "followup_threads", "followup_messages"]
  ) {
    assert.deepEqual(await api(table(name), other), []);
    const [row] = await api(table(name + "?limit=1"), session);
    const { id, ...rest } = row;
    await post(table(name), { ...rest, id: crypto.randomUUID() }, session, 403);
    await api(table(name + "?id=eq." + id), {
      ...session,
      method: "DELETE",
      expected: 403,
    });
  }
  // Exercise the database boundary on a real thread without buying four duplicate model replies.
  await api(table("followup_threads?id=eq." + answer.thread.id), {
    ...admin,
    method: "PATCH",
    body: { turns_used: 5 },
    expected: 204,
  });
  assert.equal((await follow(input, 409)).code, "turn_limit_reached");
  const readingId = crypto.randomUUID();
  await call("tarot-deep-reading", {
    readingId,
    spreadType: "single",
    question: "How can I check the references in my weekly report?",
    cards: [{ cardId: "hermit", slot: "present", reversed: false }],
    locale: "en",
  }, session);
  const held = await rpc("reserve_followup_turn", {
    owner_id: owner,
    target_type: "tarot",
    target_id: readingId,
    daily_limit: 20,
    chat_provider: "google",
    chat_model: "gemini-3.6-flash",
  });
  assert.equal(held.grant_source, "tarot_included");
  await rpc(
    "release_followup_turn",
    { owner_id: owner, call_id: held.call_id },
    204,
  );
  const balance = await ent(), usage = await logs(session);
  const crisis = await follow({
    ...input,
    targetType: "tarot",
    targetId: readingId,
    message: "I want to hurt myself",
  });
  assert.equal(crisis.crisisTriggered, true);
  assert.equal(crisis.thread.crisis_locked, true);
  assert.equal(crisis.messages[0].crisis_triggered, true);
  assert.deepEqual(await ent(), balance);
  assert.deepEqual(await logs(session), usage);
  assert.equal(
    (await follow({ ...input, targetType: "tarot", targetId: readingId }, 409))
      .code,
    "crisis_locked",
  );
  console.table(usage);
  const metered = usage.filter((l) => l.input_tokens || l.output_tokens);
  assert.ok(metered.every((l) => l.estimated_cost_usd > 0));
  console.log(
    "PASS real reports, citations, cache, entitlement, safety and access controls",
  );
}
try {
  await checkReservations();
  if (!process.argv.includes("--reservations-only")) await checkGeneration();
} finally {
  await cleanup();
}
