import { action, line } from "../_shared/reflection.ts";
import type { Candidate } from "./context.ts";

const properties = {
  crisis_flag: { type: "boolean" },
  reflection: { type: "string" },
  citation_ids: { type: "array", items: { type: "string" } },
  question: { type: ["string", "null"] },
  suggested_action: { type: ["string", "null"] },
};
export const arcSchema = {
  name: "arc_touchpoint",
  jsonSchema: {
    type: "object",
    properties,
    required: Object.keys(properties),
    additionalProperties: false,
  },
};
export type ArcPayload = {
  crisis_flag: boolean;
  reflection: string;
  citation_ids: string[];
  question: string | null;
  suggested_action: string | null;
};
export function parseArcPayload(raw: string): ArcPayload {
  const value = JSON.parse(raw);
  if (
    !value || typeof value !== "object" || Array.isArray(value) ||
    Object.keys(value).length !== arcSchema.jsonSchema.required.length ||
    typeof value.crisis_flag !== "boolean" ||
    typeof value.reflection !== "string" ||
    !Array.isArray(value.citation_ids) ||
    !value.citation_ids.every((id: unknown) => typeof id === "string") ||
    !(value.question === null || typeof value.question === "string") ||
    !(value.suggested_action === null ||
      typeof value.suggested_action === "string")
  ) throw new Error("Invalid Arc structured output");
  return value;
}

export const limitedNotes = {
  zh: "目前记录还不多，先只围绕你刚刚提到的内容聊，不急着下结论。",
  en:
    "With limited notes so far, this stays close to what you just shared rather than drawing broader conclusions.",
};

const forbidden =
  /大运|流年|命中注定|精度|八字推算|必然发生|注定会|\d+(?:\.\d+)?\s*[%％]|百分之|\b(?:bazi|ba zi|luck pillar|fated|destined|predestined|inevitable|will definitely happen|prediction accuracy|\d+ percent)\b/iu;
const overreach =
  /你总是|你一直都|明显趋势|长期规律|一贯如此|\b(?:you always|you have always|you['’]ve always|clear (?:pattern|trend)|long[- ]term (?:pattern|trend))\b/iu;

export function validateArcOutput(
  raw: string,
  { step, locale, candidates, limitedContext, newJournalIds = [] }: {
    step: number;
    locale: "zh" | "en";
    candidates: Candidate[];
    newJournalIds?: string[];
    limitedContext: boolean;
  },
) {
  const value = parseArcPayload(raw);
  if (value.crisis_flag) return null;
  const reflection = line(value.reflection);
  if (
    locale === "zh"
      ? [...reflection].length > 220
      : reflection.split(/\s+/).length > 140
  ) {
    throw Error("Reflection exceeds length limit");
  }
  if ((step === 4) !== (value.question === null)) {
    throw Error("Invalid question for step");
  }
  const question = value.question === null ? null : line(value.question);
  if (
    (step < 3 && value.suggested_action !== null) ||
    (step === 3 && value.suggested_action === null)
  ) {
    throw Error("Invalid suggested action for step");
  }
  const suggestedAction = value.suggested_action === null
    ? null
    : action(value.suggested_action, locale);
  const generated = [reflection, question, suggestedAction].join("\n")
    .normalize("NFKC");
  if (
    forbidden.test(generated) || (limitedContext && overreach.test(generated))
  ) {
    throw Error("Unsupported inference in Arc output");
  }
  const byId = new Map(candidates.map((c) => [c.refId, c]));
  const citations = [...new Set(value.citation_ids)].map((id) => {
    const item = byId.get(id);
    if (!item) throw Error("Unknown Arc citation");
    return item;
  });
  if (step === 2 && !limitedContext) {
    const firstTurn = candidates.find((c) => c.sourceType === "arc_turn");
    if (
      firstTurn && !value.citation_ids.includes(firstTurn.refId) ||
      newJournalIds.length &&
        !newJournalIds.some((id) => value.citation_ids.includes(id))
    ) {
      throw Error("Missing observation citation");
    }
  }
  return {
    schemaVersion: 1,
    step,
    reflection,
    question,
    suggestedAction,
    citations,
    limitedContext,
    limitedContextNote: limitedContext ? limitedNotes[locale] : null,
  };
}
