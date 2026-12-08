import {
  chat,
  cost,
  embed,
  embeddingModel,
  type Key,
  type Model,
  primary,
  secondary,
  type Usage,
} from "./providers.ts";
import { crisisFeedback, type Input } from "./contract.ts";
import { detectsCrisis } from "./crisis.ts";

export class HttpError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}
class ProviderError extends HttpError {}
export class JournalBackend {
  key: Key;
  userId: string;
  limit: number;
  constructor(key: Key, userId: string, limit = 20) {
    this.key = key;
    this.userId = userId;
    this.limit = limit;
  }

  private async db(path: string, method: string, body: unknown) {
    const service = this.key("SUPABASE_SERVICE_ROLE_KEY");
    const res = await fetch(this.key("SUPABASE_URL") + "/rest/v1/" + path, {
      method,
      headers: {
        apikey: service,
        Authorization: "Bearer " + service,
        "content-type": "application/json",
      },
      body: JSON.stringify(body),
    });
    if (!res.ok) {
      throw new HttpError(
        500,
        "Journal storage HTTP " + res.status + " (" + path.split("?")[0] + ")",
      );
    }
    const text = await res.text();
    return text ? JSON.parse(text) : null;
  }
  private async metered<T>(
    model: Model,
    feature: string,
    operation: (usage: Usage) => Promise<T>,
  ) {
    const provider = model === primary ? "openai" : "google";
    const usage = { input: 0, output: 0 };
    let id: string;
    if (feature === "journal_feedback") {
      const limit = this.limit;
      if (!Number.isSafeInteger(limit) || limit < 0) {
        throw new Error("Invalid daily limit");
      }
      id = await this.db("rpc/reserve_journal_call", "POST", {
        owner_id: this.userId,
        daily_limit: limit,
        chat_provider: provider,
        chat_model: model,
      });
      if (!id) throw new HttpError(429, "Daily journal limit reached");
    } else {
      id = crypto.randomUUID();
      await this.db("ai_usage_logs", "POST", {
        id,
        user_id: this.userId,
        feature,
        model,
        provider,
        status: "running",
      });
    }
    const finish = (status: string) =>
      this.db("ai_usage_logs?id=eq." + id, "PATCH", {
        status,
        input_tokens: usage.input,
        output_tokens: usage.output,
        estimated_cost_usd: cost(model, usage),
      });
    let result: T;
    try {
      result = await operation(usage);
    } catch (error) {
      await finish("failed");
      throw new ProviderError(
        502,
        model + ": " +
          (error instanceof Error ? error.message : "Provider failed"),
      );
    }
    await finish("success");
    return result;
  }
  generate(model: typeof primary | typeof secondary, input: Input) {
    return this.metered(
      model,
      "journal_feedback",
      (usage) => chat(model, input, this.key, usage),
    );
  }
  vector(
    text: string,
    query = false,
    feature = query ? "memory_query" : "journal_embedding",
  ) {
    return this.metered(
      embeddingModel,
      feature,
      (usage) =>
        embed(
          text,
          query ? "RETRIEVAL_QUERY" : "RETRIEVAL_DOCUMENT",
          this.key,
          usage,
        ),
    );
  }
  async feedback(input: Input) {
    let result;
    if (detectsCrisis(input.content)) {
      result = crisisFeedback;
    } else {
      try {
        result = await this.generate(primary, input);
      } catch (error) {
        if (!(error instanceof ProviderError)) throw error;
        result = await this.generate(secondary, input);
      }
    }
    const memory = result.extractedMemory;
    const vector = memory ? await this.vector(memory.summary) : null;
    await this.db("rpc/save_journal_memory", "POST", {
      owner_id: this.userId,
      entry_id: input.entryId,
      memory,
      embedding_value: vector,
    });
    return result;
  }
}
