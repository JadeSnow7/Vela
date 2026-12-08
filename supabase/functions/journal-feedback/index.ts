import { HttpError, JournalBackend } from "./backend.ts";
import { parseInput } from "./contract.ts";

function key(name: string) {
  const value = Deno.env.get(name);
  if (!value) throw new Error("Missing configuration: " + name);
  return value;
}
Deno.serve(async (request) => {
  try {
    const authorization = request.headers.get("Authorization");
    if (!authorization || !/^Bearer [^\s]+$/i.test(authorization)) {
      throw new HttpError(401, "Login required");
    }
    const user = await fetch(key("SUPABASE_URL") + "/auth/v1/user", {
      headers: {
        Authorization: authorization,
        apikey: key("SUPABASE_ANON_KEY"),
      },
    });
    if (!user.ok) {
      throw new HttpError(
        user.status >= 500 ? 503 : 401,
        "Could not verify session",
      );
    }
    const { id } = await user.json();
    if (typeof id !== "string" || !id) {
      throw new HttpError(401, "Invalid session");
    }
    if (request.method !== "POST") throw new HttpError(405, "POST required");
    let input;
    try {
      input = parseInput(await request.json());
    } catch {
      throw new HttpError(400, "Invalid journal input");
    }
    const backend = new JournalBackend(
      key,
      id,
      Number(Deno.env.get("DAILY_JOURNAL_AI_LIMIT") ?? "20"),
    );
    return Response.json(await backend.feedback(input));
  } catch (error) {
    if (error instanceof HttpError) {
      return Response.json({ error: error.message }, { status: error.status });
    }
    return Response.json({ error: "Journal service unavailable" }, {
      status: 500,
    });
  }
});
