import { sql } from 'drizzle-orm';
import { screen } from 'expo-router/testing-library';

import ThoughtsRoute from '@/app/(tabs)/index';
import NewThoughtRoute from '@/app/thoughts/new';
import { beliefRatings } from '@/db/schema';
import { createThought, getThought } from '@/features/thoughts/data/thoughts-repository';
import { moveRatingSlider } from '@/tests/helpers/rating-slider';
import { newUser, renderWithDb } from '@/tests/helpers/render-with-db';
import { createTestDb } from '@/tests/helpers/test-db';

const routes = { index: ThoughtsRoute, 'thoughts/new': NewThoughtRoute };

const DEC_4 = Date.UTC(2026, 11, 4, 12);
const DEC_6 = Date.UTC(2026, 11, 6, 12);

const exam = { situation: 'Before the maths exam', anxiousThought: "I'll fail", rating: 8 };
const lunch = { situation: 'Lunch break', anxiousThought: 'Nobody wants to talk to me', rating: 5 };

const rows = () => screen.getAllByRole('button', { name: /Rating \d+\.$/ });
const newThoughtButton = () => screen.getByRole('button', { name: 'New thought' });
const emptyMessage = () => screen.queryByText(/No thoughts yet/);

describe('Thoughts list', () => {
  it('TL-001: a row shows the anxious thought, situation, capture date and rating', async () => {
    const db = createTestDb();
    createThought(db, exam, DEC_6);

    await renderWithDb(routes, { db });

    expect(screen.getByText("I'll fail")).toBeOnTheScreen();
    expect(screen.getByText('Before the maths exam')).toBeOnTheScreen();
    expect(screen.getByText('6 Dec')).toBeOnTheScreen();
    expect(screen.getByText('8')).toBeOnTheScreen();
  });

  it('TL-002: the later thought is listed above the earlier one', async () => {
    const db = createTestDb();
    createThought(db, exam, DEC_4);
    createThought(db, lunch, DEC_6);

    await renderWithDb(routes, { db });

    const labels = rows().map((row) => row.props.accessibilityLabel as string);
    expect(labels).toHaveLength(2);
    expect(labels[0]).toContain('Nobody wants to talk to me');
    expect(labels[1]).toContain("I'll fail");
  });

  it('TL-003: a long anxious thought is cut to two lines and the situation to one', async () => {
    const db = createTestDb();
    const long = 'I will fail and everyone will notice and nobody will ever forget it. '.repeat(6);
    createThought(db, { ...exam, anxiousThought: long, situation: 'x '.repeat(100) }, DEC_6);

    await renderWithDb(routes, { db });

    expect(screen.getByText(long)).toHaveProp('numberOfLines', 2);
    expect(screen.getByText('x '.repeat(100))).toHaveProp('numberOfLines', 1);
  });

  it('TL-004: with more than one rating, the row shows the most recent', async () => {
    const db = createTestDb();
    const id = createThought(db, exam, DEC_4);
    db.insert(beliefRatings).values({ thoughtId: id, value: 3, createdAt: DEC_6 }).run();

    await renderWithDb(routes, { db });

    expect(rows()[0].props.accessibilityLabel).toContain('Rating 3.');
    expect(screen.queryByText('8')).not.toBeOnTheScreen();
  });

  it('TL-005: with nothing saved, the message and the New thought button are shown', async () => {
    await renderWithDb(routes);

    expect(emptyMessage()).toBeOnTheScreen();
    expect(newThoughtButton()).toBeOnTheScreen();
  });

  it('TL-006 and TC-001: saving the first thought replaces the message, and a new thought lands on top', async () => {
    const db = createTestDb();
    await renderWithDb(routes, { db });
    const user = newUser();

    async function capture(situation: string, thought: string, rating: number) {
      await user.press(newThoughtButton());
      await user.type(screen.getByLabelText('Situation'), situation);
      await user.type(screen.getByLabelText('Anxious thought'), thought);
      await moveRatingSlider(rating);
      await user.press(screen.getByRole('button', { name: 'Save' }));
    }

    await capture('Before the maths exam', "I'll fail", 8);

    expect(screen).toHavePathname('/');
    expect(emptyMessage()).not.toBeOnTheScreen();
    expect(rows()).toHaveLength(1);

    // Move the first thought's time back so the second is clearly newer, not just saved later.
    db.run(sql`UPDATE thoughts SET created_at = 1000`);
    expect(getThought(db, 1)?.createdAt).toBe(1000);
    await capture('Lunch break', 'Nobody wants to talk to me', 5);

    const labels = rows().map((row) => row.props.accessibilityLabel as string);
    expect(labels[0]).toContain('Nobody wants to talk to me');
    expect(labels[1]).toContain("I'll fail");
    expect(getThought(db, 1)?.currentRating).toBe(8);
  });

  it('TL-007: New thought opens the capture form when thoughts exist', async () => {
    const db = createTestDb();
    createThought(db, exam, DEC_6);
    await renderWithDb(routes, { db });

    await newUser().press(newThoughtButton());

    expect(screen).toHavePathname('/thoughts/new');
  });

  it('TL-008: New thought opens the capture form when the list is empty', async () => {
    await renderWithDb(routes);

    await newUser().press(newThoughtButton());

    expect(screen).toHavePathname('/thoughts/new');
  });
});
