import { Database } from "./database.ts";
import { HttpError } from "./http_error.ts";
import {
  cost,
  embed,
  embeddingModel,
  type Key,
  type Model,
  type Usage,
} from "./providers.ts";

export class ProviderError extends HttpError {}
export class MeteredModels {
  protected key: Key;
  protected userId: string;
  private storage: Database;
  constructor(key: Key, userId: string) {
    this.key = key;
    this.userId = userId;
    this.storage = new Database(key, userId, "");
  }
  protected db(path: string, method: string, body: unknown) {
    return this.storage.db(path, method, body, true);
  }
  protected async metered<T>(
    id: string,
    model: Model,
    operation: (usage: Usage) => Promise<T>,
  ) {
    const usage = { input: 0, output: 0 };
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
  async vector(
    text: string,
    query = false,
    feature = query ? "memory_query" : "journal_embedding",
  ) {
    const id = crypto.randomUUID();
    await this.db("ai_usage_logs", "POST", {
      id,
      user_id: this.userId,
      feature,
      model: embeddingModel,
      provider: "google",
      status: "running",
    });
    return this.metered(
      id,
      embeddingModel,
      (usage) =>
        embed(
          text,
          query ? "RETRIEVAL_QUERY" : "RETRIEVAL_DOCUMENT",
          this.key,
          usage,
        ),
    );
  }
}
