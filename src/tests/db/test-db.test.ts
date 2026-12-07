import { sql } from 'drizzle-orm';

import { createTestDb } from '@/tests/helpers/test-db';

describe('test database helper', () => {
  it('applies the migrations, creating the thoughts and belief_ratings tables', () => {
    const db = createTestDb();

    const rows = db.all<{ name: string }>(
      sql`SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ('thoughts', 'belief_ratings') ORDER BY name`,
    );

    expect(rows.map((row) => row.name)).toEqual(['belief_ratings', 'thoughts']);
  });

  it('gives every call its own empty database', () => {
    const first = createTestDb();
    const second = createTestDb();

    first.run(
      sql`INSERT INTO thoughts (situation, anxious_thought, created_at, updated_at) VALUES ('a', 'b', 1, 1)`,
    );

    expect(second.all(sql`SELECT * FROM thoughts`)).toHaveLength(0);
  });
});
