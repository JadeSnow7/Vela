export type Input = {
  entryId: string;
  content: string;
  moods: string[];
  locale: "zh" | "en";
  dayElement?: string;
  vision90Days?: string;
};
export const crisisFeedback = {
  crisisTriggered: true,
  affirmation: null,
  microAction: null,
  extractedMemory: null,
} as const;

function record(x: unknown): x is Record<string, unknown> {
  return typeof x === "object" && x !== null && !Array.isArray(x);
}
function nonempty(x: unknown): x is string {
  return typeof x === "string" && x.trim().length > 0;
}
function strings(x: unknown): x is string[] {
  return Array.isArray(x) && x.every(nonempty);
}
export function parseInput(x: unknown): Input {
  if (
    !record(x) || typeof x.entryId !== "string" ||
    !/^[\da-f]{8}-(?:[\da-f]{4}-){3}[\da-f]{12}$/i.test(x.entryId) ||
    !nonempty(x.content) || [...x.content].length > 10000 ||
    !strings(x.moods) || x.moods.length > 32 ||
    x.moods.some((s) => s.length > 64) ||
    (x.locale !== "zh" && x.locale !== "en") ||
    [x.dayElement, x.vision90Days].some((v) =>
      v !== undefined && (!nonempty(v) || v.length > 2000)
    )
  ) {
    throw new Error("Invalid journal input");
  }
  return x as Input;
}
export function parseFeedback(raw: string, locale: Input["locale"]) {
  let x: unknown;
  try {
    x = JSON.parse(raw);
  } catch {
    throw new Error("Feedback is not JSON");
  }
  if (!record(x) || typeof x.crisis_flag !== "boolean") {
    throw new Error("Invalid crisis_flag");
  }
  if (x.crisis_flag) return crisisFeedback;
  const { affirmation, micro_action, extracted_memory: memory } = x;
  const length = (s: string) =>
    locale === "zh" ? [...s.trim()].length : s.trim().split(/\s+/u).length;
  if (
    !nonempty(affirmation) ||
    length(affirmation) > (locale === "zh" ? 30 : 20) ||
    /[.!?。！？]+\s*[^.!?。！？\s]/u.test(affirmation.trim())
  ) throw new Error("Invalid affirmation");
  if (
    !nonempty(micro_action) ||
    length(micro_action) > (locale === "zh" ? 20 : 14)
  ) throw new Error("Invalid micro_action");
  if (
    !record(memory) || !strings(memory.events) || !strings(memory.people) ||
    !strings(memory.emotions) || !nonempty(memory.summary)
  ) throw new Error("Invalid extracted_memory");
  return {
    crisisTriggered: false,
    affirmation: affirmation.trim(),
    microAction: micro_action.trim(),
    extractedMemory: {
      events: memory.events,
      emotions: memory.emotions,
      people: memory.people,
      summary: memory.summary.trim(),
    },
  } as const;
}
