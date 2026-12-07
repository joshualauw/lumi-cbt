import { userEvent } from '@testing-library/react-native';
import { act, renderRouter, screen } from 'expo-router/testing-library';

import TabsLayout from '@/app/(tabs)/_layout';
import ExercisesRoute from '@/app/(tabs)/exercises';
import ThoughtsRoute from '@/app/(tabs)/index';
import { DatabaseProvider } from '@/db/provider';
import { createTestDb } from '@/tests/helpers/test-db';

// The Thoughts area reads data, so the real tab layout is wrapped in a provider backed by an
// in-memory database (the root layout's migration gate is left out).
const db = createTestDb();

function LayoutWithDb() {
  return (
    <DatabaseProvider db={db}>
      <TabsLayout />
    </DatabaseProvider>
  );
}

const routes = { _layout: LayoutWithDb, index: ThoughtsRoute, exercises: ExercisesRoute };

// Tab items are exposed as buttons labelled with the area name, with a `selected` state.
const thoughtsTab = () => screen.getByRole('button', { name: 'Thoughts' });
const exercisesTab = () => screen.getByRole('button', { name: 'Exercises' });
const newUser = () => userEvent.setup({ advanceTimers: jest.advanceTimersByTime });

describe('app navigation', () => {
  it('AN-001: bar lists both areas', async () => {
    await renderRouter(routes);

    expect(thoughtsTab()).toBeOnTheScreen();
    expect(exercisesTab()).toBeOnTheScreen();
  });

  it('AN-002: tapping Exercises shows the Exercises area and marks it selected', async () => {
    await renderRouter(routes);

    await newUser().press(exercisesTab());

    expect(screen).toHavePathname('/exercises');
    expect(exercisesTab()).toBeSelected();
    expect(thoughtsTab()).not.toBeSelected();
  });

  it('AN-003: tapping Thoughts while on Exercises returns to Thoughts', async () => {
    await renderRouter(routes, { initialUrl: '/exercises' });

    await newUser().press(thoughtsTab());

    expect(screen).toHavePathname('/');
    expect(thoughtsTab()).toBeSelected();
    expect(exercisesTab()).not.toBeSelected();
  });

  it('AN-004: bar stays visible on both areas', async () => {
    await renderRouter(routes);

    expect(thoughtsTab()).toBeOnTheScreen();
    expect(exercisesTab()).toBeOnTheScreen();

    await newUser().press(exercisesTab());

    expect(thoughtsTab()).toBeOnTheScreen();
    expect(exercisesTab()).toBeOnTheScreen();
  });

  it('AN-005: a fresh start opens on Thoughts', async () => {
    await renderRouter(routes);

    expect(screen).toHavePathname('/');
    expect(thoughtsTab()).toBeSelected();
  });

  it('AN-006: restarting after leaving on Exercises opens on Thoughts', async () => {
    const first = await renderRouter(routes);
    await newUser().press(exercisesTab());
    expect(screen).toHavePathname('/exercises');
    await act(async () => first.unmount());

    await renderRouter(routes);

    expect(screen).toHavePathname('/');
    expect(thoughtsTab()).toBeSelected();
  });

  it('AN-008: Exercises placeholder shows only the name Exercises', async () => {
    await renderRouter({ index: ExercisesRoute });

    const texts = screen.getAllByText(/.+/);
    expect(texts).toHaveLength(1);
    expect(texts[0]).toHaveTextContent('Exercises');
  });
});
