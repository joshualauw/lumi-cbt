import { eq, sql } from 'drizzle-orm';

import { beliefRatings, thoughts } from '@/db/schema';
import type { AppDatabase } from '@/db/types';
import {
  createThought,
  deleteThought,
  getThought,
  listThoughts,
  updateThoughtText,
} from '@/features/thoughts/data/thoughts-repository';
import { createTestDb } from '@/tests/helpers/test-db';

const input = { situation: 'Before the maths exam', anxiousThought: "I'll fail", rating: 8 };

const ratingsFor = (db: AppDatabase, thoughtId: number) =>
  db.select().from(beliefRatings).where(eq(beliefRatings.thoughtId, thoughtId)).all();

describe('thoughts repository', () => {
  let db: AppDatabase;

  beforeEach(() => {
    db = createTestDb();
  });

  it('TC-001: capturing stores the thought and its rating as the first belief rating', () => {
    const id = createThought(db, input, 1000);

    expect(getThought(db, id)).toEqual({
      id,
      situation: 'Before the maths exam',
      anxiousThought: "I'll fail",
      createdAt: 1000,
      updatedAt: 1000,
      currentRating: 8,
    });
    const ratings = ratingsFor(db, id);
    expect(ratings).toHaveLength(1);
    expect(ratings[0]).toMatchObject({ value: 8, createdAt: 1000 });
  });

  it('TC-008: editing changes the text only and leaves the rating alone', () => {
    const id = createThought(db, input, 1000);

    updateThoughtText(
      db,
      id,
      { situation: 'Maths exam, Monday', anxiousThought: 'I will fail it' },
      2000,
    );

    expect(getThought(db, id)).toMatchObject({
      situation: 'Maths exam, Monday',
      anxiousThought: 'I will fail it',
      createdAt: 1000,
      updatedAt: 2000,
      currentRating: 8,
    });
    expect(ratingsFor(db, id)).toHaveLength(1);
  });

  it('TC-014: deleting a thought leaves none of its text or ratings stored', () => {
    const doomed = createThought(db, input, 1000);
    const kept = createThought(
      db,
      { ...input, anxiousThought: 'Nobody likes me', rating: 5 },
      2000,
    );
    db.insert(beliefRatings).values({ thoughtId: doomed, value: 3, createdAt: 1500 }).run();

    deleteThought(db, doomed);

    expect(getThought(db, doomed)).toBeUndefined();
    expect(ratingsFor(db, doomed)).toHaveLength(0);
    expect(
      db
        .select()
        .from(thoughts)
        .all()
        .map((row) => row.id),
    ).toEqual([kept]);
    expect(ratingsFor(db, kept)).toHaveLength(1);
  });

  it('TL-002: the list is newest first', () => {
    const older = createThought(db, { ...input, anxiousThought: 'older' }, 1000);
    const newer = createThought(db, { ...input, anxiousThought: 'newer' }, 2000);

    expect(listThoughts(db).map((thought) => thought.id)).toEqual([newer, older]);
  });

  it('TL-002: thoughts saved at the same moment are listed with the last saved first', () => {
    const first = createThought(db, input, 1000);
    const second = createThought(db, input, 1000);

    expect(listThoughts(db).map((thought) => thought.id)).toEqual([second, first]);
  });

  it('TL-004: the current rating is the most recent belief rating', () => {
    const id = createThought(db, input, 1000);
    db.insert(beliefRatings).values({ thoughtId: id, value: 5, createdAt: 2000 }).run();
    db.insert(beliefRatings).values({ thoughtId: id, value: 3, createdAt: 3000 }).run();

    expect(getThought(db, id)?.currentRating).toBe(3);
    expect(listThoughts(db)[0].currentRating).toBe(3);
  });

  it('TL-004: a later rating wins even when an earlier row was added after it', () => {
    const id = createThought(db, input, 1000);
    db.insert(beliefRatings).values({ thoughtId: id, value: 2, createdAt: 5000 }).run();
    db.insert(beliefRatings).values({ thoughtId: id, value: 9, createdAt: 4000 }).run();

    expect(getThought(db, id)?.currentRating).toBe(2);
  });

  it('refuses a rating outside 0 to 10', () => {
    const id = createThought(db, input, 1000);

    expect(() =>
      db.insert(beliefRatings).values({ thoughtId: id, value: 11, createdAt: 2000 }).run(),
    ).toThrow();
    expect(() => createThought(db, { ...input, rating: -1 })).toThrow();
    expect(db.all(sql`SELECT * FROM thoughts`)).toHaveLength(1);
  });

  it('refuses a rating for a thought that does not exist', () => {
    expect(() =>
      db.insert(beliefRatings).values({ thoughtId: 999, value: 4, createdAt: 1 }).run(),
    ).toThrow();
  });
});
