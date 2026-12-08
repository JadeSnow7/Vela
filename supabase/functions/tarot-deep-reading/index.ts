import { HttpError } from "../journal-feedback/backend.ts";
import { TarotBackend } from "./backend.ts";
import { parseInput } from "./contract.ts";

import { key, session } from "../_shared/session.ts";
Deno.serve(async (request) => {
  try {
    const { id, authorization } = await session(request);
    if (request.method !== "POST") throw new HttpError(405, "POST required");
    let input;
    try {
      input = parseInput(await request.json());
    } catch {
      throw new HttpError(400, "Invalid tarot input");
    }
    const result = await new TarotBackend(key, id, authorization).generate(
      input,
    );
    return Response.json(result, { status: "code" in result ? 402 : 200 });
  } catch (error) {
    if (error instanceof HttpError) {
      return Response.json({ error: error.message }, { status: error.status });
    }
    return Response.json({ error: "Reading service unavailable" }, {
      status: 500,
    });
  }
});
