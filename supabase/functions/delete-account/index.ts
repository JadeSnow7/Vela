import { key, session } from "../_shared/session.ts";
import { HttpError } from "../journal-feedback/backend.ts";

import { createAppleClientSecret, revokeAppleAuthorization } from "./apple.ts";

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return new Response(null, { status: 405, headers: { Allow: "POST" } });
  }
  try {
    const { id } = await session(request);
    const body = await request.json().catch(() => null);
    if (body?.confirm !== true) {
      throw new HttpError(400, "Confirmation required");
    }
    const service = key("SUPABASE_SERVICE_ROLE_KEY");
    const url = key("SUPABASE_URL") + "/auth/v1/admin/users/" +
      encodeURIComponent(id);
    const headers = { apikey: service, Authorization: "Bearer " + service };
    const details = await fetch(url, { headers });
    if (!details.ok) throw new HttpError(502, "Account lookup failed");
    const user = await details.json();
    // GoTrue can omit identities for a guest who has never linked a provider.
    if (
      user.id !== id || (!Array.isArray(user.identities) &&
        !(user.is_anonymous === true && user.identities == null))
    ) {
      throw new HttpError(502, "Invalid account details");
    }
    if (
      user.identities?.some((i: { provider?: string } | null) =>
        typeof i?.provider !== "string" || !i.provider
      )
    ) {
      throw new HttpError(502, "Invalid account identities");
    }
    const apple = user.identities?.find((i: { provider: string }) =>
      i.provider === "apple"
    );
    if (apple) {
      const code = body.apple_authorization_code;
      if (typeof code !== "string" || !code.trim()) {
        return Response.json({
          error: "Apple re-authentication required",
          code: "apple_reauth_required",
        }, { status: 400 });
      }
      const subject = apple.identity_data?.sub ?? apple.id;
      if (typeof subject !== "string" || !subject) {
        throw new HttpError(502, "Missing Apple identity");
      }
      const clientId = Deno.env.get("APPLE_CLIENT_ID") || "com.huaodong.vela";
      const secret = await createAppleClientSecret(
        key("APPLE_TEAM_ID"),
        key("APPLE_KEY_ID"),
        key("APPLE_PRIVATE_KEY"),
        clientId,
      );
      await revokeAppleAuthorization(code, subject, clientId, secret);
    }
    const result = await fetch(url, { method: "DELETE", headers });
    if (!result.ok) throw new HttpError(502, "Account deletion failed");
    return Response.json({ deleted: true });
  } catch (e) {
    return Response.json(
      { error: e instanceof HttpError ? e.message : "Account deletion failed" },
      { status: e instanceof HttpError ? e.status : 500 },
    );
  }
});
