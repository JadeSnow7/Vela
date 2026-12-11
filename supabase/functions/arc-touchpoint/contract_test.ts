import assert from "node:assert/strict";
import { arcSchema, parseArcPayload } from "./contract.ts";

Deno.test("Arc output requires every declared field and rejects extra fields or invalid types", () => {
  const valid = {
    crisis_flag: false,
    reflection: "One small step.",
    citation_ids: [],
    question: null,
    suggested_action: null,
  };
  const parse = (value: unknown) => parseArcPayload(JSON.stringify(value));
  assert.deepEqual(parse(valid), valid);
  for (const field of arcSchema.jsonSchema.required) {
    assert.throws(() =>
      parse(
        Object.fromEntries(Object.entries(valid).filter(([k]) => k !== field)),
      )
    );
  }
  for (
    const value of [
      null,
      [],
      { ...valid, extra: true },
      { ...valid, reflection: null },
      { ...valid, crisis_flag: "false" },
      { ...valid, question: 1 },
      { ...valid, suggested_action: {} },
      { ...valid, citation_ids: [1] },
    ]
  ) assert.throws(() => parse(value));
  assert.throws(() => parseArcPayload("{"), SyntaxError);
});

import { limitedNotes, validateArcOutput } from "./contract.ts";
const cited = {
  refId: "journal-1",
  sourceType: "journal" as const,
  dateKey: "2026-12-11",
  excerpt: "I wrote: you always say it was 75%.",
};
const sample = {
  crisis_flag: false,
  reflection: "You mentioned a short break.",
  question: "What did you notice?",
  suggested_action: null,
  citation_ids: [],
};
const validate = (
  step: number,
  changes: Record<string, unknown> = {},
  limitedContext = false,
  locale: "zh" | "en" = "en",
) =>
  validateArcOutput(JSON.stringify({ ...sample, ...changes }), {
    step,
    locale,
    candidates: [cited],
    limitedContext,
  });
Deno.test("Arc step contracts preserve only server-sourced citations and bounded actions", () => {
  for (const step of [1, 2]) {
    assert.equal(validate(step)?.suggestedAction, null);
    assert.throws(() =>
      validate(step, { suggested_action: "Note one detail." })
    );
  }
  for (const step of [1, 2, 3]) {
    assert.throws(() => validate(step, { question: null }));
  }
  assert.throws(() => validate(3));
  for (
    const suggested_action of [
      "Perhaps walk outside.",
      "Write " + "a ".repeat(14),
    ]
  ) assert.throws(() => validate(3, { suggested_action }));
  assert.throws(() =>
    validate(3, { suggested_action: "写" + "字".repeat(20) }, false, "zh")
  );
  assert.equal(
    validate(3, { suggested_action: "写一句观察" }, false, "zh")
      ?.suggestedAction,
    "写一句观察",
  );
  assert.equal(validate(4, { question: null })?.question, null);
  assert.throws(() => validate(4));
  assert.throws(() =>
    validate(4, { question: null, suggested_action: "Maybe rest." })
  );
  assert.equal(
    validate(4, { question: null, suggested_action: "Note one detail." })
      ?.suggestedAction,
    "Note one detail.",
  );
  assert.deepEqual(
    validate(2, { citation_ids: [cited.refId, cited.refId] }, true)?.citations,
    [cited],
  );
  assert.throws(() => validate(2, { citation_ids: ["not supplied"] }));
});
Deno.test("Arc limits apply to generated text, in both languages; crisis returns no display payload", () => {
  assert.equal(validate(1)?.limitedContextNote, null);
  assert.equal(validate(2, {}, true)?.limitedContextNote, limitedNotes.en);
  assert.equal(
    validate(2, {}, true, "zh")?.limitedContextNote,
    limitedNotes.zh,
  );
  for (
    const word of [
      "大运",
      "流年",
      "命中注定",
      "精度",
      "75%",
      "八字推算",
      "必然发生",
      "destined",
    ]
  ) assert.throws(() => validate(1, { question: word }));
  for (
    const claim of [
      "你总是",
      "你一直都",
      "明显趋势",
      "长期规律",
      "You always",
      "a clear pattern",
    ]
  ) assert.throws(() => validate(2, { reflection: claim }, true));
  for (const reflection of [" ", "word ".repeat(141)]) {
    assert.throws(() => validate(1, { reflection }));
  }
  assert.throws(() =>
    validate(1, { reflection: "🌱".repeat(221) }, false, "zh")
  );
  assert.equal(
    validate(1, { reflection: "🌱".repeat(220) }, false, "zh")?.schemaVersion,
    1,
  );
  assert.equal(
    validate(3, {
      crisis_flag: true,
      reflection: "discard",
      citation_ids: ["unknown"],
    }),
    null,
  );
});

Deno.test("T2 cites the opening and a new journal independently of older background", () => {
  const turn = { ...cited, sourceType: "arc_turn" as const, refId: "opening" };
  const args = {
    step: 2,
    locale: "en" as const,
    candidates: [turn, cited],
    newJournalIds: [cited.refId],
    limitedContext: false,
  };
  const parse = (citation_ids: string[]) =>
    validateArcOutput(JSON.stringify({ ...sample, citation_ids }), args);
  assert.throws(() => parse([turn.refId]));
  assert.throws(() => parse([cited.refId]));
  assert.deepEqual(parse([turn.refId, cited.refId])?.citations, [turn, cited]);
});
