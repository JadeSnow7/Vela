import { HttpError, JournalBackend } from "../journal-feedback/backend.ts";
import { detectsCrisis } from "../journal-feedback/crisis.ts";
import {
  chatJson,
  cost,
  deepModel,
  type Key,
  primary,
} from "../journal-feedback/providers.ts";
import { type Citation, type Input, parseReading, prompt } from "./contract.ts";

export class TarotBackend {
  readonly key: Key;
  readonly owner: string;
  readonly token: string;
  constructor(key: Key, owner: string, token: string) {
    this.key = key;
    this.owner = owner;
    this.token = token;
  }
  async db(path: string, method = "GET", body?: unknown, admin = false) {
    const apiKey = this.key(
      admin ? "SUPABASE_SERVICE_ROLE_KEY" : "SUPABASE_ANON_KEY",
    );
    const res = await fetch(this.key("SUPABASE_URL") + "/rest/v1/" + path, {
      method,
      headers: {
        apikey: apiKey,
        Authorization: admin ? "Bearer " + apiKey : this.token,
        "content-type": "application/json",
      },
      body: JSON.stringify(body),
    });
    if (!res.ok) {
      throw new HttpError(
        500,
        "Storage HTTP " + res.status + " (" + path.split("?")[0] + ")",
      );
    }
    const raw = await res.text();
    return raw ? JSON.parse(raw) : null;
  }
  async candidates(input: Input): Promise<Citation[]> {
    const chunks = await this.db(
      "memory_chunks?select=id&source_type=eq.journal&limit=1",
    );
    if (!chunks.length) return [];
    const query = input.question.trim() ||
      [input.vision90Days, ...input.cards.map((c) => c.slot + " " + c.cardId)]
        .filter(Boolean).join(" ");
    const vector = await new JournalBackend(this.key, this.owner).vector(
      query,
      true,
    );
    const matches = await this.db("rpc/match_memory_chunks", "POST", {
      query_embedding: vector,
      match_count: 3,
    });
    const ids = matches.filter((
      m: { similarity: number; source_type: string },
    ) => m.similarity >= 0.55 && m.source_type === "journal").map((
      m: { source_id: string },
    ) => m.source_id);
    if (!ids.length) return [];
    const rows = await this.db(
      "journal_entries?select=id,local_date_key,content&user_id=eq." +
        this.owner + "&crisis_triggered=is.false&id=in.(" +
        ids.map(encodeURIComponent).join(",") + ")",
    );
    return rows.map((
      r: { id: string; local_date_key: string; content: string },
    ) => ({
      journalId: r.id,
      localDateKey: r.local_date_key,
      excerpt: [...r.content].slice(0, 320).join(""),
    }));
  }
  async generate(
    input: Input,
    firstModel: typeof deepModel | typeof primary = deepModel,
  ) {
    const entitlements = () => this.db("rpc/get_my_entitlements", "POST", {});
    const answer = async (reading: unknown, crisisTriggered: boolean) => ({
      reading,
      crisisTriggered,
      entitlements: await entitlements(),
    });
    if (detectsCrisis(input.question)) return answer(null, true);
    const service = (name: string, body: unknown) =>
      this.db("rpc/" + name, "POST", body, true);
    const provider = (model: string) => model === primary ? "openai" : "google";
    const hold = await service("reserve_deep_reading_call", {
      owner_id: this.owner,
      daily_limit: 20,
      chat_provider: provider(firstModel),
      chat_model: firstModel,
      requested_reading: input.readingId,
    });
    if (hold.code === "already_complete") {
      const [row] = await this.db("tarot_readings?id=eq." + input.readingId);
      return answer(row.deep_reading, row.crisis_triggered);
    }
    if (hold.code === "entitlement_required") {
      return { code: hold.code, entitlements: hold.entitlements };
    }
    if (hold.code) {
      throw new HttpError(hold.code === "daily_limit" ? 429 : 409, hold.code);
    }
    let reading;
    try {
      const candidates = await this.candidates(input);
      const data = JSON.stringify({ ...input, journals: candidates });
      const models = firstModel === primary
        ? [primary] as const
        : [deepModel, primary] as const;
      for (const model of models) {
        const usage = { input: 0, output: 0 };
        let failure: unknown;
        try {
          reading = parseReading(
            await chatJson(model, prompt, data, this.key, usage),
            input.locale,
            candidates,
          );
        } catch (error) {
          failure = error;
        }
        const metrics = {
          model,
          provider: provider(model),
          input_tokens: usage.input,
          output_tokens: usage.output,
          estimated_cost_usd: cost(model, usage),
        };
        if (failure && model === deepModel) {
          await this.db("ai_usage_logs", "POST", {
            ...metrics,
            user_id: this.owner,
            feature: "tarot_provider_attempt",
            status: "failed",
            reading_id: input.readingId,
          }, true);
          continue;
        }
        await this.db(
          "ai_usage_logs?id=eq." + hold.call_id,
          "PATCH",
          metrics,
          true,
        );
        if (failure) {
          throw new HttpError(
            502,
            failure instanceof Error
              ? failure.message
              : "Reading generation failed",
          );
        }
        break;
      }
      if (reading === undefined) throw Error("No reading result");
      await service("finish_deep_reading", {
        owner_id: this.owner,
        call_id: hold.call_id,
        spread: input.spreadType,
        question_text: input.question,
        drawn_cards: input.cards,
        result: reading,
        citations: reading?.citations.map((c) => c.journalId) ?? [],
        crisis: reading === null,
      });
    } catch (error) {
      await service("release_deep_reading_call", {
        owner_id: this.owner,
        call_id: hold.call_id,
        grant_source: hold.grant_source,
        final_status: "failed",
      });
      throw error;
    }
    return answer(reading, reading === null);
  }
}
