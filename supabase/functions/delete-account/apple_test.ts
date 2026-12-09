import assert from "node:assert/strict";
import { createAppleClientSecret, revokeAppleAuthorization } from "./apple.ts";

const alg = { name: "ECDSA", hash: "SHA-256" };
const enc = new TextEncoder();
const encode = (bytes: Uint8Array) =>
  btoa(String.fromCharCode(...bytes)).replaceAll("+", "-").replaceAll("/", "_")
    .replace(/=+$/, "");
const decode = (s: string) =>
  Uint8Array.from(
    atob(s.replaceAll("-", "+").replaceAll("_", "/")),
    (c) => c.charCodeAt(0),
  );
const json = (s: string) => JSON.parse(new TextDecoder().decode(decode(s)));

async function signingCredentials() {
  const keys = await crypto.subtle.generateKey(
    { name: "ECDSA", namedCurve: "P-256" },
    true,
    ["sign", "verify"],
  );
  const der = await crypto.subtle.exportKey("pkcs8", keys.privateKey);
  const pem = "-----BEGIN PRIVATE KEY-----\n" +
    btoa(String.fromCharCode(...new Uint8Array(der))) +
    "\n-----END PRIVATE KEY-----";
  return { ...keys, pem };
}

Deno.test("Apple client secret verifies with P-256 using either PEM newline format", async () => {
  const keys = await signingCredentials();
  const team = crypto.randomUUID(),
    kid = crypto.randomUUID(),
    client = "com.huaodong.vela";
  for (const pem of [keys.pem, keys.pem.replaceAll("\n", "\\n")]) {
    const [header, claims, signature] =
      (await createAppleClientSecret(team, kid, pem, client)).split(".");
    const body = json(claims);
    assert.deepEqual(json(header), { alg: "ES256", kid });
    assert.deepEqual(body, {
      iss: team,
      iat: body.iat,
      exp: body.iat + 300,
      aud: "https://appleid.apple.com",
      sub: client,
    });
    assert(Math.abs(Date.now() / 1000 - body.iat) < 3);
    assert(
      await crypto.subtle.verify(
        alg,
        keys.publicKey,
        decode(signature),
        enc.encode(header + "." + claims),
      ),
    );
  }
});

Deno.test("exchange a single-use code and revoke its token over loopback HTTP", async () => {
  const keys = await signingCredentials();
  const clientId = "com.huaodong.vela", subject = crypto.randomUUID();
  const secret = await createAppleClientSecret(
    crypto.randomUUID(),
    crypto.randomUUID(),
    keys.pem,
    clientId,
  );
  const codes = new Set<string>(), tokens = new Map<string, string>();
  let kind = "refresh_token";
  const server = Deno.serve(
    { hostname: "127.0.0.1", port: 0, onListen() {} },
    async (req) => {
      const form = await req.formData();
      if (
        req.method !== "POST" || form.get("client_id") !== clientId ||
        form.get("client_secret") !== secret
      ) {
        return new Response(null, { status: 401 });
      }
      if (
        new URL(req.url).pathname === "/auth/token" &&
        form.get("grant_type") === "authorization_code" &&
        codes.delete(String(form.get("code")))
      ) {
        const token = crypto.randomUUID();
        tokens.set(token, kind);
        const now = Math.floor(Date.now() / 1000);
        const claims = {
          iss: "https://appleid.apple.com",
          aud: clientId,
          sub: subject,
          iat: now,
          exp: now + 300,
        };
        const data = [{ alg: "ES256" }, claims].map((v) =>
          encode(enc.encode(JSON.stringify(v)))
        ).join(".");
        const signature = await crypto.subtle.sign(
          alg,
          keys.privateKey,
          enc.encode(data),
        );
        return Response.json({
          [kind]: token,
          id_token: data + "." +
            encode(new Uint8Array(signature)),
        });
      }
      const token = String(form.get("token"));
      if (
        new URL(req.url).pathname === "/auth/revoke" &&
        tokens.get(token) === form.get("token_type_hint") &&
        tokens.delete(token)
      ) {
        return new Response(null, { status: 200 });
      }
      return new Response(null, { status: 400 });
    },
  );
  const base = "http://127.0.0.1:" + server.addr.port;
  try {
    for (kind of ["refresh_token", "access_token"]) {
      const code = crypto.randomUUID();
      codes.add(code);
      await revokeAppleAuthorization(code, subject, clientId, secret, base);
      assert.equal(tokens.size, 0);
      await assert.rejects(
        () => revokeAppleAuthorization(code, subject, clientId, secret, base),
        /re-authentication failed/,
      );
    }
    const code = crypto.randomUUID();
    codes.add(code);
    await assert.rejects(
      () =>
        revokeAppleAuthorization(
          code,
          crypto.randomUUID(),
          clientId,
          secret,
          base,
        ),
      /does not match/,
    );
    assert.equal(tokens.size, 1);
  } finally {
    await server.shutdown();
  }
});
