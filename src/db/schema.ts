import { sql } from 'drizzle-orm';
import { check, index, integer, sqliteTable, text } from 'drizzle-orm/sqlite-core';

// Timestamps are epoch milliseconds.
export const thoughts = sqliteTable('thoughts', {
  id: integer('id').primaryKey({ autoIncrement: true }),
  situation: text('situation').notNull(),
  anxiousThought: text('anxious_thought').notNull(),
  createdAt: integer('created_at').notNull(),
  updatedAt: integer('updated_at').notNull(),
});

// One row per belief rating. The rating given at capture is the first row;
// the current rating is the latest row for the thought.
export const beliefRatings = sqliteTable(
  'belief_ratings',
  {
    id: integer('id').primaryKey({ autoIncrement: true }),
    thoughtId: integer('thought_id')
      .notNull()
      .references(() => thoughts.id, { onDelete: 'cascade' }),
    value: integer('value').notNull(),
    createdAt: integer('created_at').notNull(),
  },
  (table) => [
    check('belief_ratings_value_range', sql`${table.value} BETWEEN 0 AND 10`),
    index('belief_ratings_thought_created_idx').on(table.thoughtId, table.createdAt),
  ],
);

export type Thought = typeof thoughts.$inferSelect;
export type NewThought = typeof thoughts.$inferInsert;
export type BeliefRating = typeof beliefRatings.$inferSelect;
