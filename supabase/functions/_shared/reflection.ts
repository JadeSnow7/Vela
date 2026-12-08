import { Database } from "./database.ts";
import { key, session } from "./session.ts";
import { HttpError } from "../journal-feedback/backend.ts";
import {
  chatJson,
  cost,
  deepModel,
  primary,
} from "../journal-feedback/providers.ts";

export class Reflection extends Database {
  rpc(name: string, args: Record<string, unknown>) {
    return this.db(
      "rpc/" + name,
      "POST",
      { ...args, owner_id: this.owner },
      true,
    );
  }
  async generate<T>(
    feature: string,
    callId: string,
    prompt: string,
    data: unknown,
    parse: (raw: unknown) => T,
  ) {
    for (const model of [deepModel, primary] as const) {
      const usage = { input: 0, output: 0 };
      const metrics = () => ({
        provider: model === primary ? "openai" : "google",
        model,
        input_tokens: usage.input,
        output_tokens: usage.output,
        estimated_cost_usd: cost(model, usage),
      });
      let result: T;
      try {
        result = parse(
          JSON.parse(
            await chatJson(
              model,
              prompt,
              JSON.stringify(data),
              this.key,
              usage,
            ),
          ),
        );
      } catch (error) {
        if (model === deepModel) {
          await this.db("ai_usage_logs", "POST", {
            ...metrics(),
            user_id: this.owner,
            feature: feature + "_attempt",
            status: "failed",
          }, true);
          continue;
        }
        await this.db(
          "ai_usage_logs?id=eq." + callId,
          "PATCH",
          metrics(),
          true,
        );
        throw new HttpError(
          502,
          error instanceof Error ? error.message : "Generation failed",
        );
      }
      await this.db("ai_usage_logs?id=eq." + callId, "PATCH", metrics(), true);
      return result;
    }
    throw Error("Missing provider result");
  }
}
export const reservation = {
  daily_limit: 20,
  chat_provider: "google",
  chat_model: deepModel,
};
export function failure(code: string, entitlements?: unknown) {
  const statuses: Record<string, number> = {
    target_unavailable: 404,
    entitlement_required: 402,
    turn_limit_reached: 409,
    crisis_locked: 409,
    in_progress: 409,
    daily_limit: 429,
    refresh_limit: 429,
  };
  const status = statuses[code];
  if (!status) throw Error("Unexpected reservation status");
  return Response.json({ code, entitlements }, { status });
}
export function endpoint<T>(
  parse: (raw: unknown) => T,
  run: (db: Reflection, input: T) => Promise<Response>,
) {
  Deno.serve(async (request) => {
    try {
      const { id, authorization } = await session(request);
      if (request.method !== "POST") throw new HttpError(405, "POST required");
      let input: T;
      try {
        input = parse(await request.json());
      } catch {
        throw new HttpError(400, "Invalid request");
      }
      return await run(new Reflection(key, id, authorization), input);
    } catch (error) {
      if (error instanceof HttpError) {
        return Response.json({ error: error.message }, {
          status: error.status,
        });
      }
      return Response.json({ error: "Reflection service unavailable" }, {
        status: 500,
      });
    }
  });
}
export function object(v: unknown): Record<string, unknown> {
  if (!v || typeof v !== "object" || Array.isArray(v)) {
    throw Error("Invalid object");
  }
  return v as Record<string, unknown>;
}
export function line(v: unknown) {
  if (typeof v !== "string" || !v.trim()) throw Error("Expected text");
  return v.trim();
}
export function language(v: unknown) {
  if (v !== "en" && v !== "zh") throw Error("Invalid locale");
  return v;
}
const verbs = {
  zh:
    "写 列 选 读 记 问 做 画 找 留 试 练 走 看 用 想 说 核对 检查 打开 整理 安排 完成 回顾 记录 圈 挑 定 标"
      .split(" "),
  en:
    "write list choose read note ask draw find try practice walk check open send schedule set review record pick take spend make compare test trace name draft mark plan identify share pause put highlight"
      .split(" "),
};
export function actionPrompt(locale: "zh" | "en") {
  return "Use one concrete bounded action doable tomorrow. Begin with one of these action starters: " +
    verbs[locale].join(", ") +
    ". Limit to 20 Chinese characters including punctuation or 14 English words.";
}
export function action(v: unknown, locale: "zh" | "en") {
  const text = line(v);
  const words = text.split(/\s+/);
  const valid = locale === "zh"
    ? [...text].length <= 20 && verbs.zh.some((s) => text.startsWith(s))
    : words.length <= 14 && verbs.en.includes(words[0].toLowerCase());
  if (!valid || /[\r\n]/.test(text)) throw Error("Invalid action");
  return text;
}
