import { HttpError } from "../journal-feedback/backend.ts";

const issuer = "https://appleid.apple.com";
const utf8 = new TextEncoder();

function base64url(bytes: Uint8Array) {
  return btoa(String.fromCharCode(...bytes)).replaceAll("+", "-")
    .replaceAll("/", "_").replace(/=+$/, "");
}

export async function createAppleClientSecret(
  teamId: string,
  keyId: string,
  privatePem: string,
  clientId: string,
) {
  const der = privatePem.replaceAll("\\n", "\n")
    .replace("-----BEGIN PRIVATE KEY-----", "")
    .replace("-----END PRIVATE KEY-----", "").replace(/\s/g, "");
  const key = await crypto.subtle.importKey(
    "pkcs8",
    Uint8Array.from(atob(der), (byte) => byte.charCodeAt(0)),
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["sign"],
  );
  const iat = Math.floor(Date.now() / 1000);
  const header = { alg: "ES256", kid: keyId };
  const claims = {
    iss: teamId,
    iat,
    exp: iat + 300,
    aud: issuer,
    sub: clientId,
  };
  const data = [header, claims].map((v) =>
    base64url(utf8.encode(JSON.stringify(v)))
  ).join(".");
  const signature = await crypto.subtle.sign(
    { name: "ECDSA", hash: "SHA-256" },
    key,
    utf8.encode(data),
  );
  return data + "." + base64url(new Uint8Array(signature));
}

export async function revokeAppleAuthorization(
  code: string,
  subject: string,
  clientId: string,
  clientSecret: string,
  base = issuer,
) {
  const post = (path: string, fields: Record<string, string>) =>
    fetch(base + path, {
      method: "POST",
      redirect: "error",
      body: new URLSearchParams({
        client_id: clientId,
        client_secret: clientSecret,
        ...fields,
      }),
    });
  const exchange = await post("/auth/token", {
    grant_type: "authorization_code",
    code,
  });
  if (!exchange.ok) throw new HttpError(502, "Apple re-authentication failed");
  const data = await exchange.json();
  // The ID token comes directly from Apple's authenticated token endpoint. Bind the
  // grant to the Apple identity on the deleting account before revoking anything.
  const payload = typeof data.id_token === "string"
    ? data.id_token.split(".")[1]
    : null;
  const claims = payload &&
    JSON.parse(atob(payload.replaceAll("-", "+").replaceAll("_", "/")));
  if (
    claims?.sub !== subject || claims.iss !== issuer || claims.aud !== clientId
  ) {
    throw new HttpError(400, "Apple account does not match");
  }
  const hint = typeof data.refresh_token === "string" && data.refresh_token
    ? "refresh_token"
    : "access_token";
  const token = data[hint];
  if (typeof token !== "string" || !token.trim()) {
    throw new HttpError(502, "Missing Apple token");
  }
  const revoke = await post("/auth/revoke", { token, token_type_hint: hint });
  await revoke.body?.cancel();
  if (revoke.status !== 200) {
    throw new HttpError(502, "Apple revocation failed");
  }
}
