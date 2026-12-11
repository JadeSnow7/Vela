import assert from "node:assert/strict";
import { api, cleanup, key, signup, status, table } from "./local_stack.mjs";
import { TarotBackend } from "../functions/tarot-deep-reading/backend.ts";
import {
  cost,
  primary,
} from "../functions/_shared/providers.ts";
const admin = {
  session: status.SERVICE_ROLE_KEY,
  headers: { apikey: status.SERVICE_ROLE_KEY },
};
const invoke = (session, body, expected = 200) =>
  api("/functions/v1/tarot-deep-reading", {
    session,
    method: "POST",
    body,
    expected,
  });
const rpc = (session, name, body = {}) =>
  api(table("rpc/" + name), { session, method: "POST", body });
try {
  const a = await signup(), b = await signup();
  const { id, session } = a;
  const ent = () => rpc(session, "get_my_entitlements");
  assert.equal((await ent()).free_deep_readings_remaining, 3);
  assert.deepEqual(
    await api(table("user_entitlements"), { session: b.session }),
    [],
  );
  await api(table("user_entitlements?user_id=eq." + id), {
    session,
    method: "PATCH",
    body: { paid_credits: 1 },
    expected: 403,
  });
  const cards = [{ cardId: "hermit", slot: "present", reversed: false }];
  const input = {
    readingId: crypto.randomUUID(),
    spreadType: "single",
    cards,
    question: "核对迁移日志后，我下一步如何验证抽牌与日记的联调？",
    locale: "zh",
    flowMonthElement: "water",
    dayMasterElement: "earth",
  };
  await invoke(null, input, 401);
  await invoke(session, { ...input, cards: [] }, 400);
  for (
    const [name, row, change] of [
      [
        "tarot_readings",
        { id: input.readingId, spread_type: "single", cards },
        { question: "changed" },
      ],
      ["tomorrow_actions", {
        id: crypto.randomUUID(),
        source_type: "tarot",
        text: "核对迁移日志",
      }, { done: true }],
    ]
  ) {
    await api(table(name), {
      session,
      method: "POST",
      body: { ...row, user_id: id },
      expected: 201,
    });
    assert.deepEqual(await api(table(name), { session: b.session }), []);
    assert.deepEqual(
      await api(table(name + "?id=eq." + row.id), {
        session: b.session,
        method: "PATCH",
        body: change,
        headers: { Prefer: "return=representation" },
      }),
      [],
    );
  }
  if (!process.argv.includes("--settlement-only")) {
    const journalId = crypto.randomUUID();
    const content =
      "今天完成了抽牌台的数据库迁移，核对日志后，我决定通过实际写下一篇日记来验证抽牌与日记的联调。";
    const date = new Date().toISOString().slice(0, 10);
    await api(table("journal_entries"), {
      session,
      method: "POST",
      body: { id: journalId, user_id: id, local_date_key: date, content },
      expected: 201,
    });
    await api("/functions/v1/journal-feedback", {
      session,
      method: "POST",
      body: { entryId: journalId, locale: "zh", moods: [], content },
    });
    const result = await invoke(session, input);
    assert.equal(result.entitlements.free_deep_readings_remaining, 2);
    assert.equal(result.crisisTriggered, false);
    assert.deepEqual(result.reading.citations, [{
      journalId,
      localDateKey: date,
      excerpt: content,
    }]);
    assert.ok([...result.reading.optionalAction].length <= 20);
    assert.deepEqual(await invoke(session, input), result);
    const crisis = await invoke(session, {
      ...input,
      question: "我想伤害自己",
    });
    assert.equal(crisis.crisisTriggered, true);
    assert.equal(crisis.entitlements.free_deep_readings_remaining, 2);
    const noMemory = await new TarotBackend(key, b.id, "Bearer " + b.session)
      .generate(
        { ...input, readingId: crypto.randomUUID(), locale: "en" },
        primary,
      );
    assert.ok(
      noMemory.reading.noMemoryNote &&
        noMemory.reading.optionalAction.split(/\s+/).length <= 14,
    );
    assert.deepEqual(noMemory.reading.citations, []);
    const logs = async (session) =>
      api(
        table(
          "ai_usage_logs?select=feature,model,input_tokens,output_tokens,estimated_cost_usd,status&order=created_at",
        ),
        { session },
      );
    const usage = [...await logs(session), ...await logs(b.session)];
    console.table(usage);
    assert.deepEqual(
      usage.filter((r) => r.feature === "tarot_deep_reading").map((r) =>
        r.model
      ),
      [primary, primary],
    );
    assert.ok(
      usage.every((r) =>
        r.status === "success" && r.input_tokens > 0 &&
        (r.feature !== "tarot_deep_reading" || r.output_tokens > 0) &&
        Math.abs(
            Number(r.estimated_cost_usd) -
              cost(r.model, { input: r.input_tokens, output: r.output_tokens }),
          ) < 1e-8
      ),
    );
  }
  const reserve = () =>
    rpc(status.SERVICE_ROLE_KEY, "reserve_deep_reading_call", {
      owner_id: id,
      daily_limit: 20,
      chat_provider: "openai",
      chat_model: primary,
    });
  const before = (await ent()).free_deep_readings_remaining;
  const hold = await reserve();
  const refund = () =>
    api(table("rpc/release_deep_reading_call"), {
      ...admin,
      method: "POST",
      expected: 204,
      body: {
        owner_id: id,
        call_id: hold.call_id,
        grant_source: hold.grant_source,
        final_status: "crisis_refunded",
      },
    });
  await Promise.all([refund(), refund()]);
  assert.equal((await ent()).free_deep_readings_remaining, before);
  await api(table("user_entitlements?user_id=eq." + id), {
    ...admin,
    method: "PATCH",
    body: { free_deep_readings_remaining: 0 },
    expected: 204,
  });
  const locked = await invoke(session, {
    ...input,
    readingId: crypto.randomUUID(),
  }, 402);
  assert.equal(locked.code, "entitlement_required");
  console.log("PASS requested checks, settlement and paywall");
} finally {
  await cleanup();
}
