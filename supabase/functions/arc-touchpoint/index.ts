import {
  endpoint,
  language,
  object,
  Reflection,
} from "../_shared/reflection.ts";
import { HttpError } from "../_shared/http_error.ts";
import { detectsCrisis } from "../_shared/crisis.ts";
import { chatJson, cost, primary } from "../_shared/providers.ts";
import { MeteredModels } from "../_shared/metered_models.ts";
import { arcSchema, validateArcOutput } from "./contract.ts";
import { buildContext } from "./context.ts";
import { prompt } from "./prompts.ts";

function uuid(value: unknown) {
  if (
    typeof value !== "string" ||
    !/^[a-f\d]{8}(?:-[a-f\d]{4}){3}-[a-f\d]{12}$/i.test(value)
  ) throw Error("Invalid UUID");
  return value.toLowerCase();
}
function bounded(value: unknown, max: number, min = 1) {
  if (typeof value !== "string") throw Error("Expected text");
  const text = value.trim();
  const length = [...text].length;
  if (length > max || length < min || text.includes("\0")) {
    throw Error("Invalid text");
  }
  return text;
}
function parse(raw: unknown) {
  const v = object(raw), arcId = uuid(v.arcId);
  const fields = (...names: string[]) => {
    if (
      Object.keys(v).some((k) => !["action", "arcId", ...names].includes(k))
    ) throw Error("Unknown field");
  };
  switch (v.action) {
    case "shelve":
      fields();
      return { action: "shelve", arcId } as const;
    case "feedback": {
      fields("feedback", "note");
      if (
        typeof v.feedback !== "string" ||
        !["clearer", "lighter", "still_thinking", "not_helpful"].includes(
          v.feedback,
        )
      ) throw Error("Invalid feedback");
      return {
        action: "feedback",
        arcId,
        feedback: v.feedback,
        note: v.note == null ? null : bounded(v.note, 500, 0) || null,
      } as const;
    }
    case "submit": {
      const step = v.step;
      if (
        typeof step !== "number" || !Number.isInteger(step) || step < 1 ||
        step > 4
      ) throw Error("Invalid step");
      fields(
        "step",
        "userInput",
        "requestId",
        "locale",
        ...(step === 1 ? ["topic", "timeZoneId", "selfContext"] : []),
      );
      return {
        action: "submit",
        arcId,
        step,
        requestId: uuid(v.requestId),
        userInput: bounded(v.userInput, 2000),
        locale: language(v.locale),
        topic: step === 1 ? bounded(v.topic, 500) : null,
        timeZoneId: step === 1 ? bounded(v.timeZoneId, 255) : null,
        selfContext: v.selfContext == null
          ? null
          : bounded(v.selfContext, 1000, 0) || null,
      } as const;
    }
    default:
      throw Error("Invalid action");
  }
}

const statuses: Record<string, number> = {
  invalid_request: 400,
  invalid_timezone: 400,
  entitlement_required: 402,
  not_found: 404,
  arc_unavailable: 404,
  request_conflict: 409,
  arc_closed: 409,
  wrong_step: 409,
  in_progress: 409,
  active_arc_exists: 409,
  cooldown: 409,
  daily_limit: 429,
  inactive_call: 409,
  arc_changed: 409,
  not_active: 409,
  not_completed: 409,
  feedback_conflict: 409,
};
function response(
  result: {
    code: string;
    next_eligible_at?: string;
    arc?: unknown;
    touchpoint?: unknown;
  },
) {
  const { code, arc, touchpoint } = result;
  if (code === "ok" || code === "replay") {
    return Response.json({ code, arc, touchpoint });
  }
  if (!statuses[code]) throw Error("Unexpected Arc status");
  return Response.json({ code, nextEligibleAt: result.next_eligible_at }, {
    status: statuses[code],
  });
}

async function indexSummary(db: Reflection, arcId: string, summary: string) {
  try {
    const embedding = await new MeteredModels(db.key, db.owner).vector(
      summary,
      false,
      "arc_summary_embedding",
    );
    await db.db("memory_chunks", "POST", {
      user_id: db.owner,
      source_type: "arc_summary",
      source_id: arcId,
      summary,
      embedding,
    }, true);
  } catch (error) {
    // The completed touchpoint is already durable. Keep indexing failures observable without logging user text.
    console.error(
      "Arc summary indexing failed",
      error instanceof Error ? error.name : "Error",
    );
  }
}

endpoint(parse, async (db, v) => {
  if (v.action === "feedback") {
    return response(
      await db.rpc("save_arc_feedback", {
        p_arc_id: v.arcId,
        p_feedback: v.feedback,
        p_note: v.note,
      }),
    );
  }
  if (v.action === "shelve") {
    return response(await db.rpc("shelve_arc", { p_arc_id: v.arcId }));
  }
  const hash = await crypto.subtle.digest(
    "SHA-256",
    new TextEncoder().encode(JSON.stringify(v)),
  );
  const fingerprint = Array.from(
    new Uint8Array(hash),
    (b) => b.toString(16).padStart(2, "0"),
  ).join("");
  const hold = await db.rpc("reserve_arc_touchpoint", {
    p_arc_id: v.arcId,
    p_expected_step: v.step,
    p_request_id: v.requestId,
    p_input_fingerprint: fingerprint,
    p_topic: v.topic,
    p_self_context: v.selfContext,
    p_time_zone_id: v.timeZoneId,
    p_require_entitlement: Deno.env.get("ARC_REQUIRE_ENTITLEMENT") === "true",
  });
  if (hold.code !== "reserved") return response(hold);

  let payload: ReturnType<typeof validateArcOutput> = null;
  const usage = { input: 0, output: 0 };
  let result;
  let modelMs: number | undefined;
  try {
    if (
      ![v.userInput, v.topic, v.selfContext].some((t) =>
        t !== null && detectsCrisis(t)
      )
    ) {
      const context = await buildContext(
        db,
        v.arcId,
        v.step,
        v.userInput,
        v.locale,
      );
      if (
        v.step === 1 &&
        (v.topic !== context.topic || v.selfContext !== context.selfContext ||
          v.timeZoneId !== context.timeZoneId)
      ) throw new HttpError(409, "request_conflict");
      const started = performance.now();
      const raw = await chatJson(
        primary,
        prompt(v.step, v.locale, context.limitedContext),
        JSON.stringify({ ...context, userInput: v.userInput }),
        db.key,
        usage,
        { schema: arcSchema, timeoutMs: 30000 },
      );
      modelMs = Math.round(performance.now() - started);
      payload = validateArcOutput(raw, {
        ...context,
        step: v.step,
        locale: v.locale,
      });
    }
    result = await db.rpc("commit_arc_touchpoint", {
      p_call_id: hold.call_id,
      p_user_input: v.userInput,
      p_context_snapshot: payload
        ? {
          citations: payload.citations,
          limitedContext: payload.limitedContext,
        }
        : {},
      p_ai_payload: payload,
      p_crisis: payload === null,
      p_input_tokens: usage.input,
      p_output_tokens: usage.output,
      p_estimated_cost_usd: cost(primary, usage),
    });
    if (result.code !== "ok") {
      throw new HttpError(statuses[result.code] ?? 500, result.code);
    }
  } catch (error) {
    await db.rpc("release_arc_touchpoint", { p_call_id: hold.call_id });
    if (usage.input || usage.output) {
      await db.db(
        "ai_usage_logs?id=eq." + hold.call_id + "&status=eq.failed",
        "PATCH",
        {
          input_tokens: usage.input,
          output_tokens: usage.output,
          estimated_cost_usd: cost(primary, usage),
        },
        true,
      );
    }
    if (error instanceof HttpError) {
      if (error.status === 409) return response({ code: error.message });
      throw error;
    }
    const timedOut = error instanceof Error && error.name === "TimeoutError";
    throw new HttpError(
      timedOut ? 504 : 502,
      timedOut ? "Arc generation timed out" : error instanceof Error &&
          error.message === "Structured output refused"
        ? error.message
        : "Arc generation failed",
    );
  }
  if (v.step === 4 && payload) {
    await indexSummary(db, v.arcId, payload.reflection);
  }
  const reply = response(result);
  if (modelMs !== undefined) {
    reply.headers.set("Server-Timing", "model;dur=" + modelMs);
  }
  return reply;
});
