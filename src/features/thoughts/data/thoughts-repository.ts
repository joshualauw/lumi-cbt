import { desc, eq, sql } from 'drizzle-orm';

import { beliefRatings, thoughts } from '@/db/schema';
import type { AppDatabase } from '@/db/types';

export type ThoughtText = {
  situation: string;
  anxiousThought: string;
};

export type NewThoughtInput = ThoughtText & {
  /** Belief rating at capture, 0 to 10. It becomes the thought's first rating. */
  rating: number;
};

export type ThoughtSummary = ThoughtText & {
  id: number;
  createdAt: number;
  updatedAt: number;
  /** The most recent belief rating. */
  currentRating: number;
};

// The latest rating row for a thought; the highest id breaks ties on the same timestamp.
// Table names are written out on purpose: Drizzle drops them from column references
// in a single-table select, which would make `id` inside the subquery mean the wrong table.
const currentRatingSql = sql<number>`(
  SELECT r.value FROM belief_ratings AS r
  WHERE r.thought_id = thoughts.id
  ORDER BY r.created_at DESC, r.id DESC
  LIMIT 1
)`;

const summaryColumns = {
  id: thoughts.id,
  situation: thoughts.situation,
  anxiousThought: thoughts.anxiousThought,
  createdAt: thoughts.createdAt,
  updatedAt: thoughts.updatedAt,
  currentRating: currentRatingSql,
};

/** Saves a thought and its first belief rating together. Returns the new thought's id. */
export function createThought(
  db: AppDatabase,
  input: NewThoughtInput,
  now: number = Date.now(),
): number {
  return db.transaction((tx) => {
    const { id } = tx
      .insert(thoughts)
      .values({
        situation: input.situation,
        anxiousThought: input.anxiousThought,
        createdAt: now,
        updatedAt: now,
      })
      .returning({ id: thoughts.id })
      .get();

    tx.insert(beliefRatings).values({ thoughtId: id, value: input.rating, createdAt: now }).run();

    return id;
  });
}

/** Every thought, newest first. */
export function listThoughts(db: AppDatabase): ThoughtSummary[] {
  return db
    .select(summaryColumns)
    .from(thoughts)
    .orderBy(desc(thoughts.createdAt), desc(thoughts.id))
    .all();
}

export function getThought(db: AppDatabase, id: number): ThoughtSummary | undefined {
  return db.select(summaryColumns).from(thoughts).where(eq(thoughts.id, id)).get();
}

/** Changes the two text fields only; ratings are never touched here. */
export function updateThoughtText(
  db: AppDatabase,
  id: number,
  text: ThoughtText,
  now: number = Date.now(),
): void {
  db.update(thoughts)
    .set({ situation: text.situation, anxiousThought: text.anxiousThought, updatedAt: now })
    .where(eq(thoughts.id, id))
    .run();
}

/** Removes a thought; its belief ratings go with it (cascade). */
export function deleteThought(db: AppDatabase, id: number): void {
  db.delete(thoughts).where(eq(thoughts.id, id)).run();
}
