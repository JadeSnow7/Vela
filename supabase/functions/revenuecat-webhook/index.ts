import { timingSafeEqual } from "node:crypto";
import { Database } from "../_shared/database.ts";
import { key } from "../_shared/session.ts";

const packs = new Map([
  ["vela_pack_5", 5],
  ["vela_pack_15", 15],
  ["vela_pack_40", 40],
]);
const subscriptions = new Set(["vela_pro_monthly", "vela_pro_annual"]);
const renewals = new Set([
  "INITIAL_PURCHASE",
  "RENEWAL",
  "UNCANCELLATION",
  "PRODUCT_CHANGE",
]);
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const nonempty = (value: unknown): value is string =>
  typeof value === "string" && value.trim().length > 0;
const error = (status: number, message: string) =>
  Response.json({ error: message }, { status });

async function authorized(request: Request) {
  const expected = Deno.env.get("REVENUECAT_WEBHOOK_AUTH");
  const received = request.headers.get("Authorization");
  if (!expected || !received) return false;
  const digest = (s: string) =>
    crypto.subtle.digest(
      "SHA-256",
      new TextEncoder().encode(s.replace(/^Bearer /i, "")),
    );
  const [a, b] = await Promise.all([digest(expected), digest(received)]);
  return timingSafeEqual(new Uint8Array(a), new Uint8Array(b));
}

Deno.serve(async (request) => {
  if (request.method !== "POST")
    return new Response(null, { status: 405, headers: { Allow: "POST" } });
  if (!(await authorized(request))) return error(401, "Unauthorized");
  const payload = await request.json().catch(() => null);
  const e = payload?.event;
  if (!nonempty(e?.id) || !nonempty(e.type)) return error(400, "Invalid event");
  if (e.type === "TEST") return Response.json({ ok: true });
  if (
    !nonempty(e.app_user_id) ||
    !uuid.test(e.app_user_id) ||
    !nonempty(e.product_id)
  )
    return error(400, "Invalid user or product");
  const ms = e.expiration_at_ms;
  if (
    ms != null &&
    (!Number.isSafeInteger(ms) || ms < 0 || ms > 253402300799999)
  )
    return error(400, "Invalid expiration");
  const baseProductId = e.product_id.split(":")[0];
  const subscription = subscriptions.has(baseProductId);
  const renew = subscription && renewals.has(e.type);
  const clear = subscription && e.type === "EXPIRATION";
  if ((renew || clear) && ms == null) return error(400, "Missing expiration");
  try {
    const db = new Database(key, e.app_user_id, "");
    const result = await db.db(
      "rpc/apply_revenuecat_webhook",
      "POST",
      {
        p_event_id: e.id,
        p_user_id: e.app_user_id,
        p_event_type: e.type,
        p_product_id: e.product_id,
        p_credits_delta:
          e.type === "NON_RENEWING_PURCHASE"
            ? (packs.get(baseProductId) ?? 0)
            : 0,
        p_subscription_expires_at:
          renew || clear ? new Date(ms).toISOString() : null,
        p_clear_subscription: clear,
        p_raw_payload: payload,
      },
      true,
    );
    if (result.error === "user_not_found") return error(404, result.error);
    return Response.json({
      ok: true,
      duplicate: result.duplicate,
      entitlements: result.entitlements ?? null,
    });
  } catch {
    return error(500, "Could not record webhook");
  }
});
