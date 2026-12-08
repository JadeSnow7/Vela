// Run against the running local stack with Node 24+ from the repository root.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { loadEnvFile } from "node:process";
loadEnvFile("supabase/functions/.env");
export const status = JSON.parse(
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
  SUPABASE_ANON_KEY: status.ANON_KEY,
  SUPABASE_SERVICE_ROLE_KEY: status.SERVICE_ROLE_KEY,
};
export const key = (name) => {
  const value = credentials[name] ?? process.env[name];
  if (!value) throw Error("Missing configuration: " + name);
  return value;
};
export const users = [];
export async function api(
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
export async function signup() {
  const auth = await api("/auth/v1/signup", {
    method: "POST",
    body: {},
    expected: 200,
  });
  users.push(auth.user.id);
  return { session: auth.access_token, id: auth.user.id };
}
export const table = (name) => "/rest/v1/" + name;
export async function cleanup() {
  for (const id of users) {
    await api("/auth/v1/admin/users/" + id, {
      method: "DELETE",
      session: status.SERVICE_ROLE_KEY,
      headers: { apikey: status.SERVICE_ROLE_KEY },
    });
  }
}

// Index a live test journal verbatim so the Flutter test spends only one chat call.
export async function indexOriginal(owner, id) {
  const { JournalBackend } = await import(
    "../functions/journal-feedback/backend.ts"
  );
  const privileged = {
    session: status.SERVICE_ROLE_KEY,
    headers: { apikey: status.SERVICE_ROLE_KEY },
  };
  const [row] = await api(
    table(
      "journal_entries?select=content&id=eq." + id + "&user_id=eq." + owner +
        "&crisis_triggered=is.false",
    ),
    privileged,
  );
  const vector = await new JournalBackend(key, owner).vector(row.content);
  await api(table("rpc/save_journal_memory"), {
    ...privileged,
    method: "POST",
    expected: 204,
    body: {
      owner_id: owner,
      entry_id: id,
      memory: { summary: row.content },
      embedding_value: vector,
    },
  });
}
