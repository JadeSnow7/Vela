import { key, session } from "../_shared/session.ts";
import { HttpError } from "../journal-feedback/backend.ts";

Deno.serve(async (request) => {
  if (request.method !== "POST")
    return new Response(null, { status: 405, headers: { Allow: "POST" } });
  try {
    const { id } = await session(request);
    const body = await request.json().catch(() => null);
    if (body?.confirm !== true)
      throw new HttpError(400, "Confirmation required");
    const service = key("SUPABASE_SERVICE_ROLE_KEY");
    const result = await fetch(
      key("SUPABASE_URL") + "/auth/v1/admin/users/" + encodeURIComponent(id),
      {
        method: "DELETE",
        headers: { apikey: service, Authorization: "Bearer " + service },
      },
    );
    if (!result.ok) throw new HttpError(502, "Account deletion failed");
    return Response.json({ deleted: true });
  } catch (e) {
    return Response.json(
      { error: e instanceof HttpError ? e.message : "Account deletion failed" },
      { status: e instanceof HttpError ? e.status : 500 },
    );
  }
});
