import { HttpError } from "../_shared/http_error.ts";
import { JournalBackend } from "./backend.ts";
import { parseInput } from "./contract.ts";

import { key, session } from "../_shared/session.ts";
Deno.serve(async (request) => {
  try {
    const { id } = await session(request);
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
