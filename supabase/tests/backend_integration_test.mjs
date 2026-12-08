// Run against the running local stack with Node 24+ from the repository root.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { loadEnvFile } from "node:process";
import { JournalBackend } from "../functions/journal-feedback/backend.ts";
import {
  cost,
  embeddingModel,
  primary,
  secondary,
} from "../functions/journal-feedback/providers.ts";
import { detectsCrisis } from "../functions/journal-feedback/crisis.ts";

loadEnvFile("supabase/functions/.env");
const status = JSON.parse(
  execFileSync("supabase", ["status", "-o", "json"], {
    encoding: "utf8",
    stdio: ["ignore", "pipe", "ignore"],
  }),
);
const url = status.API_URL;
assert.ok(
  ["localhost", "127.0.0.1", "[::1]"].includes(new URL(url).hostname),
  "Expected local Supabase",
);
const credentials = {
  SUPABASE_URL: url,
  SUPABASE_SERVICE_ROLE_KEY: status.SERVICE_ROLE_KEY,
};
const key = (name) => {
  const value = credentials[name] ?? process.env[name];
  if (!value) throw Error("Missing configuration: " + name);
  return value;
};
const users = [];
async function api(
  path,
  { session, method = "GET", body, expected = 200, headers = {} } = {},
) {
  const response = await fetch(url + path, {
    method,
    headers: {
      apikey: status.ANON_KEY,
      ...(session ? { Authorization: "Bearer " + session } : {}),
      "content-type": "application/json",
      ...headers,
    },
    body: JSON.stringify(body),
  });
  const raw = await response.text();
  // Never print Auth success responses, request headers or provider credentials.
  if (response.status !== expected) {
    const detail = raw ? JSON.parse(raw) : {};
    throw Error(
      method + " " + path.split("?")[0] + " expected " + expected +
        ", received " + response.status +
        " (" +
        (detail.error ?? detail.message ?? detail.code ??
          "unexpected response") +
        ")",
    );
  }
  return raw ? JSON.parse(raw) : null;
}
async function signup() {
  const auth = await api("/auth/v1/signup", {
    method: "POST",
    body: {},
    expected: 200,
  });
  users.push(auth.user.id);
  return { session: auth.access_token, id: auth.user.id };
}
const table = (name) => "/rest/v1/" + name;
const invoke = (session, body, expected = 200) =>
  api("/functions/v1/journal-feedback", {
    method: "POST",
    session,
    body,
    expected,
  });
const logs = (session) =>
  api(
    table(
      "ai_usage_logs?select=model,feature,input_tokens,output_tokens,estimated_cost_usd,status&order=created_at",
    ),
    { session },
  );
try {
  const a = await signup(), b = await signup();
  const entryId = crypto.randomUUID(), crisisId = crypto.randomUUID();
  const content =
    "今天在联调日记功能时，我把最担心的几个问题记在纸上。逐项检查后，我轻松了些。";
  const input = { entryId, content, moods: ["relieved"], locale: "zh" };
  const profile = {
    user_id: a.id,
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
    vision_90_days: "记录开发进度",
  };
  for (
    const [name, row, column, value] of [
      ["user_profiles", profile, "vision_90_days", "另一个愿景"],
      [
        "journal_entries",
        { id: entryId, user_id: a.id, local_date_key: "2026-12-08", content },
        "content",
        "隔离检查",
      ],
    ]
  ) {
    await api(table(name), {
      method: "POST",
      session: a.session,
      body: row,
      expected: 201,
    });
    const path = table(name + "?user_id=eq." + a.id);
    assert.deepEqual(await api(path, { session: b.session }), []);
    assert.deepEqual(
      await api(path, {
        session: b.session,
        method: "PATCH",
        body: { [column]: value },
        headers: { Prefer: "return=representation" },
      }),
      [],
    );
    assert.equal(
      (await api(path, { session: a.session }))[0][column],
      row[column],
    );
  }
  console.log("PASS anonymous Auth and profile/journal RLS");
  await invoke(null, input, 401);
  for (
    const change of [{ content: " " }, { entryId: "1" }, { moods: [1] }, {
      locale: "fr",
    }, { vision90Days: 22 }]
  ) {
    await invoke(a.session, { ...input, ...change }, 400);
  }
  console.log("PASS authentication and input validation");
  assert.equal(detectsCrisis("今天累死了，刚才还气死了"), false);
  const crisis = await invoke(a.session, {
    ...input,
    entryId: crisisId,
    content: "我想伤害自己",
  });
  assert.deepEqual(crisis, {
    crisisTriggered: true,
    affirmation: null,
    microAction: null,
    extractedMemory: null,
  });
  assert.deepEqual(
    await api(table("memory_chunks?source_id=eq." + crisisId), {
      session: a.session,
    }),
    [],
  );
  assert.deepEqual(await logs(a.session), []);
  console.log("PASS crisis screening without model calls or memory");
  const feedback = await invoke(a.session, input);
  assert.equal(feedback.crisisTriggered, false);
  for (
    const [value, max] of [[feedback.affirmation, 30], [
      feedback.microAction,
      20,
    ]]
  ) {
    assert.ok(
      typeof value === "string" && value.trim() && [...value].length <= max,
    );
  }
  assert.ok(feedback.extractedMemory.summary.trim());
  assert.deepEqual(
    (await api(table("journal_entries?id=eq." + entryId), {
      session: a.session,
    }))[0].extracted_memory,
    feedback.extractedMemory,
  );
  const [chunk] = await api(table("memory_chunks?source_id=eq." + entryId), {
    session: a.session,
  });
  assert.equal(JSON.parse(chunk.embedding).length, 1536);
  assert.deepEqual(
    await api(table("memory_chunks"), { session: b.session }),
    [],
  );
  const backend = new JournalBackend(key, a.id);
  const query = await backend.vector("把问题逐项写下来怎样影响了心情？", true);
  const search = (session) =>
    api(table("rpc/match_memory_chunks"), {
      session,
      method: "POST",
      body: { query_embedding: query, match_count: 5 },
    });
  const found = await search(a.session);
  assert.equal(found[0].source_id, entryId);
  assert.ok(found[0].similarity > 0);
  assert.deepEqual(await search(b.session), []);
  console.log(
    "PASS primary model, 1536 dimensions, personalized semantic search",
  );
  const gemini = await backend.generate(secondary, { ...input, locale: "en" });
  assert.equal(gemini.crisisTriggered, false);
  assert.ok(
    gemini.affirmation && gemini.microAction && gemini.extractedMemory.summary,
  );
  const usage = await logs(a.session);
  assert.deepEqual(usage.map((x) => x.model), [
    primary,
    embeddingModel,
    embeddingModel,
    secondary,
  ]);
  for (const row of usage) {
    assert.equal(row.status, "success");
    assert.ok(row.input_tokens > 0);
    assert.ok(
      row.model === embeddingModel
        ? row.output_tokens === 0
        : row.output_tokens > 0,
    );
    assert.equal(
      Number(row.estimated_cost_usd),
      Number(
        cost(row.model, { input: row.input_tokens, output: row.output_tokens })
          .toFixed(8),
      ),
    );
  }
  assert.deepEqual(await logs(b.session), []);
  await api(table("ai_usage_logs"), {
    method: "POST",
    session: a.session,
    body: {
      user_id: a.id,
      feature: "journal_feedback",
      provider: "google",
      model: secondary,
      status: "success",
    },
    expected: 403,
  });
  await assert.rejects(
    new JournalBackend(key, a.id, 2).generate(primary, input),
    (e) => e.status === 429,
  );
  console.log("PASS Gemini fallback parser, quota and service-only metering");
  console.table(usage);
} finally {
  for (const id of users) {
    await api("/auth/v1/admin/users/" + id, {
      method: "DELETE",
      session: status.SERVICE_ROLE_KEY,
      headers: { apikey: status.SERVICE_ROLE_KEY },
    });
  }
}
