import type { Database } from "../_shared/database.ts";
import { MeteredModels } from "../_shared/metered_models.ts";
import { detectsCrisis } from "../_shared/crisis.ts";

export type Candidate = {
  refId: string;
  sourceType: "arc_turn" | "journal" | "profile_context";
  dateKey: string;
  excerpt: string;
};

type Journal = {
  id: string;
  local_date_key: string;
  content: string;
  created_at: string;
};
const journalFields =
  "journal_entries?select=id,local_date_key,content,created_at&crisis_triggered=is.false";
const clip = (text: string) => [...text].slice(0, 320).join("");

async function relevantJournals(
  db: Database,
  query: string,
): Promise<Journal[]> {
  const chunks = await db.db(
    "memory_chunks?select=id&source_type=eq.journal&limit=1",
  );
  if (!chunks.length) return [];
  const vector = await new MeteredModels(db.key, db.owner).vector(
    query,
    true,
    "arc_memory_query",
  );
  const matches: { source_id: string }[] = await db.db(
    "rpc/match_memory_chunks",
    "POST",
    {
      query_embedding: vector,
      match_count: 2,
      journal_min_similarity: 0.55,
    },
  );
  if (!matches.length) return [];
  return await db.db(
    journalFields + "&id=in.(" + matches.map((m) => m.source_id).join(",") +
      ")",
  );
}

export async function buildContext(
  db: Database,
  arcId: string,
  step: number,
  input: string,
  locale: "en" | "zh",
) {
  const [arc] = await db.db(
    "reflection_arcs?select=topic,self_context,time_zone_id,created_at,last_step_at&id=eq." +
      arcId,
  );
  const [turns, recent, semantic, profiles] = await Promise.all([
    db.db(
      "arc_touchpoints?select=id,step_number,user_input,local_date,ai_payload&crisis_triggered=is.false&arc_id=eq." +
        arcId + "&step_number=lt." + step + "&order=step_number.asc",
    ),
    db.db(
      journalFields + "&created_at=gt." + encodeURIComponent(arc.created_at) +
        "&order=created_at.desc,id.asc&limit=3",
    ) as Promise<Journal[]>,
    relevantJournals(db, input),
    db.db(
      "user_profiles?select=reality_answers,created_at&user_id=eq." + db.owner,
    ),
  ]);
  const candidates: Candidate[] = [];
  const previousPrompts: {
    step: number;
    dateKey: string;
    question: string | null;
    suggestedAction: string | null;
  }[] = [];
  for (const turn of turns) {
    candidates.push({
      refId: "arc_turn:" + turn.id,
      sourceType: "arc_turn",
      dateKey: turn.local_date,
      excerpt: clip(turn.user_input),
    });
    const question = typeof turn.ai_payload?.question === "string"
      ? turn.ai_payload.question
      : null;
    const suggestedAction = typeof turn.ai_payload?.suggestedAction === "string"
      ? turn.ai_payload.suggestedAction
      : null;
    if (question || suggestedAction) {
      previousPrompts.push({
        step: turn.step_number,
        dateKey: turn.local_date,
        question,
        suggestedAction,
      });
    }
  }
  const seen = new Set<string>();
  const newJournalIds: string[] = [];
  for (const j of [...recent, ...semantic]) {
    if (seen.has(j.id)) continue;
    seen.add(j.id);
    if (
      arc.last_step_at &&
      Date.parse(j.created_at) > Date.parse(arc.last_step_at)
    ) {
      newJournalIds.push(j.id);
    }
    candidates.push({
      refId: j.id,
      sourceType: "journal",
      dateKey: j.local_date_key,
      excerpt: clip(j.content),
    });
  }
  const profile = profiles[0];
  if (profile) {
    for (const key of ["focus", "drain", "change"]) {
      const text = profile.reality_answers?.[key];
      if (typeof text === "string" && text.trim() && !detectsCrisis(text)) {
        candidates.push({
          refId: "profile:" + key,
          sourceType: "profile_context",
          dateKey: profile.created_at.slice(0, 10),
          excerpt: clip(text),
        });
      }
    }
  }
  const brief = locale === "en"
    ? (input.match(/\p{L}+(?:['’\-]\p{L}+)*/gu) ?? []).length < 4
    : [...input.replace(/[\p{P}\p{Z}\s]/gu, "")].length < 12;
  const limitedContext = step > 1 && brief && newJournalIds.length === 0;
  return {
    topic: arc.topic,
    selfContext: arc.self_context,
    timeZoneId: arc.time_zone_id,
    candidates,
    previousPrompts,
    newJournalIds,
    limitedContext,
  };
}
