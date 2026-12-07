import { act, screen } from 'expo-router/testing-library';
import { Alert, type AlertButton } from 'react-native';

import ThoughtsRoute from '@/app/(tabs)/index';
import EditThoughtRoute from '@/app/thoughts/[id]/edit';
import ThoughtDetailRoute from '@/app/thoughts/[id]';
import { beliefRatings } from '@/db/schema';
import { createThought, getThought } from '@/features/thoughts/data/thoughts-repository';
import { newUser, renderWithDb } from '@/tests/helpers/render-with-db';
import { createTestDb } from '@/tests/helpers/test-db';

const routes = {
  index: ThoughtsRoute,
  'thoughts/[id]': ThoughtDetailRoute,
  'thoughts/[id]/edit': EditThoughtRoute,
};

const DEC_6 = Date.UTC(2026, 11, 6, 12);
const exam = { situation: 'Before the maths exam', anxiousThought: "I'll fail", rating: 8 };

const row = () => screen.getByRole('button', { name: /Rating \d+\.$/ });
const button = (name: string) => screen.getByRole('button', { name });

async function openList() {
  const db = createTestDb();
  const id = createThought(db, exam, DEC_6);
  await renderWithDb(routes, { db });
  return { db, id };
}

describe('Thought detail', () => {
  it('TL-009: tapping a row opens the detail with all four fields, Edit and Delete', async () => {
    const { id } = await openList();

    await newUser().press(row());

    expect(screen).toHavePathname(`/thoughts/${id}`);
    expect(screen.getByText('Before the maths exam')).toBeOnTheScreen();
    expect(screen.getByText("I'll fail")).toBeOnTheScreen();
    expect(screen.getByText('8 / 10')).toBeOnTheScreen();
    expect(screen.getByText('6 December 2026')).toBeOnTheScreen();
    expect(button('Edit')).toBeOnTheScreen();
    expect(button('Delete')).toBeOnTheScreen();
  });

  it('TL-009: the detail shows the most recent rating', async () => {
    const db = createTestDb();
    const id = createThought(db, exam, DEC_6);
    db.insert(beliefRatings)
      .values({ thoughtId: id, value: 4, createdAt: DEC_6 + 1000 })
      .run();
    await renderWithDb(routes, { db, initialUrl: `/thoughts/${id}` });

    expect(screen.getByText('4 / 10')).toBeOnTheScreen();
  });

  it('TL-010: leaving the detail shows the Thoughts list again', async () => {
    await openList();
    const user = newUser();
    await user.press(row());

    await user.press(button('Back'));

    expect(screen).toHavePathname('/');
    expect(row()).toBeOnTheScreen();
  });

  it('Edit opens the edit form for that thought', async () => {
    const { id } = await openList();
    const user = newUser();
    await user.press(row());

    await user.press(button('Edit'));

    expect(screen).toHavePathname(`/thoughts/${id}/edit`);
  });

  it('returns to the list when the id does not exist', async () => {
    const db = createTestDb();
    await renderWithDb(routes, { db, initialUrl: '/thoughts/999' });

    expect(screen).toHavePathname('/');
  });
});

describe('Delete a thought', () => {
  let alertSpy: jest.SpyInstance;

  beforeEach(() => {
    alertSpy = jest.spyOn(Alert, 'alert').mockImplementation(() => undefined);
  });

  afterEach(() => {
    alertSpy.mockRestore();
  });

  const alertButton = (text: string): AlertButton => {
    const buttons = alertSpy.mock.calls[0][2] as AlertButton[];
    return buttons.find((candidate) => candidate.text === text)!;
  };

  it('asks for confirmation before deleting anything', async () => {
    const { db, id } = await openList();
    const user = newUser();
    await user.press(row());

    await user.press(button('Delete'));

    expect(alertSpy).toHaveBeenCalledTimes(1);
    expect(alertSpy.mock.calls[0][0]).toBe('Delete this thought?');
    expect(alertButton('Delete').style).toBe('destructive');
    expect(getThought(db, id)).toBeDefined();
  });

  it('TC-012: confirming removes the thought and returns to a list without it', async () => {
    const { db, id } = await openList();
    const user = newUser();
    await user.press(row());
    await user.press(button('Delete'));

    await act(async () => alertButton('Delete').onPress?.());

    expect(getThought(db, id)).toBeUndefined();
    expect(screen).toHavePathname('/');
    expect(screen.queryByText("I'll fail")).not.toBeOnTheScreen();
    expect(screen.getByText(/No thoughts yet/)).toBeOnTheScreen();
  });

  it('TC-013: cancelling keeps the thought', async () => {
    const { db, id } = await openList();
    const user = newUser();
    await user.press(row());
    await user.press(button('Delete'));

    await act(async () => alertButton('Cancel').onPress?.());

    expect(getThought(db, id)).toBeDefined();
    expect(screen).toHavePathname(`/thoughts/${id}`);
    expect(screen.getByText("I'll fail")).toBeOnTheScreen();
  });
});
