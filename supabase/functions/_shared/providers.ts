export const primary = "gpt-6-luna";
export const secondary = "gemini-3.5-flash-lite";
export const embeddingModel = "gemini-embedding-001";
export const deepModel = "gemini-3.6-flash";
export type Model =
  | typeof deepModel
  | typeof primary
  | typeof secondary
  | typeof embeddingModel;
export type Usage = { input: number; output: number; responseModel?: string };
export type Key = (name: string) => string;
export function cost(model: Model, usage: Usage) {
  const [i, o] = model === primary
    ? [0.10, 0.50]
    : model === deepModel
    ? (Date.now() < Date.UTC(2027, 0, 1) ? [0.75, 3.75] : [1.50, 7.50])
    : model === secondary
    ? [0.25, 1.50]
    : [0.15, 0];
  return (usage.input * i + usage.output * o) / 1e6;
}
async function post(
  url: string,
  headers: Record<string, string>,
  body: unknown,
  model: Model,
  timeoutMs = 75000,
) {
  const res = await fetch(url, {
    method: "POST",
    headers: { "content-type": "application/json", ...headers },
    body: JSON.stringify(body),
    signal: AbortSignal.timeout(timeoutMs),
  });
  if (!res.ok) {
    const details = await res.json().catch(() => null);
    const code = details?.error?.code ?? details?.error?.status;
    const suffix = typeof code === "string" && /^[a-z_]{1,64}$/i.test(code)
      ? " (" + code + ")"
      : "";
    throw new Error(model + " HTTP " + res.status + suffix);
  }
  return await res.json();
}
function tokens(n: unknown): number {
  if (typeof n !== "number" || !Number.isSafeInteger(n) || n < 0) {
    throw new Error("Invalid provider usage");
  }
  return n;
}
export async function chatJson(
  model: Exclude<Model, typeof embeddingModel>,
  instructions: string,
  data: string,
  key: Key,
  usage: Usage,
  options?: {
    schema?: { name: string; jsonSchema: Record<string, unknown> };
    timeoutMs?: number;
  },
) {
  let raw: unknown;
  if (model === primary) {
    const response = await post(
      "https://api.openai.com/v1/chat/completions",
      {
        Authorization: "Bearer " + key("OPENAI_API_KEY"),
      },
      {
        model,
        response_format: options?.schema
          ? {
            type: "json_schema",
            json_schema: {
              name: options.schema.name,
              strict: true,
              schema: options.schema.jsonSchema,
            },
          }
          : { type: "json_object" },
        messages: [
          { role: "system", content: instructions },
          { role: "user", content: data },
        ],
      },
      model,
      options?.timeoutMs,
    );
    usage.input = tokens(response.usage?.prompt_tokens);
    usage.output = tokens(response.usage?.completion_tokens);
    const choice = response.choices?.[0];
    if (options?.schema) {
      usage.responseModel = response.model;
      if (choice?.message?.refusal) {
        throw new Error("Structured output refused");
      }
      if (choice?.finish_reason === "length") {
        throw new Error("Structured output truncated");
      }
      if (choice?.finish_reason !== "stop") {
        throw new Error("Structured output incomplete");
      }
    }
    raw = choice?.message?.content;
  } else {
    if (options?.schema) throw new Error("Strict schema requires OpenAI");
    const response = await google(model, "generateContent", key, {
      systemInstruction: { parts: [{ text: instructions }] },
      contents: [{ parts: [{ text: data }] }],
      generationConfig: { responseMimeType: "application/json" },
    }, options?.timeoutMs);
    usage.input = tokens(response.usageMetadata?.promptTokenCount);
    usage.output = tokens(
      tokens(response.usageMetadata?.totalTokenCount) - usage.input,
    );
    raw = response.candidates?.[0]?.content?.parts?.filter((
      p: { thought?: boolean },
    ) => !p.thought)
      .map((p: { text?: string }) => p.text).join("");
  }
  if (typeof raw !== "string") throw new Error("Missing feedback text");
  return raw;
}
function google(
  model: Model,
  method: string,
  key: Key,
  body: unknown,
  timeoutMs?: number,
) {
  return post(
    "https://generativelanguage.googleapis.com/v1beta/models/" + model + ":" +
      method,
    { "x-goog-api-key": key("GEMINI_API_KEY") },
    body,
    model,
    timeoutMs,
  );
}
export async function embed(
  text: string,
  taskType: "RETRIEVAL_DOCUMENT" | "RETRIEVAL_QUERY",
  key: Key,
  usage: Usage,
) {
  const response = await google(embeddingModel, "embedContent", key, {
    content: { parts: [{ text }] },
    taskType,
    outputDimensionality: 1536,
  });
  // Some embedding responses omit usageMetadata. Ask the same model's tokenizer for the exact input count.
  usage.input = tokens(
    response.usageMetadata?.promptTokenCount ??
      (await google(embeddingModel, "countTokens", key, {
        contents: [{ parts: [{ text }] }],
      })).totalTokens,
  );
  const vector: unknown = response.embedding?.values;
  if (
    !Array.isArray(vector) || vector.length !== 1536 ||
    !vector.every(Number.isFinite)
  ) throw new Error("Invalid embedding");
  return vector as number[];
}
