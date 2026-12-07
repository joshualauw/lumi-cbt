import { userEvent } from '@testing-library/react-native';
import { Stack } from 'expo-router';
import { renderRouter } from 'expo-router/testing-library';
import type { ComponentType } from 'react';

import { DatabaseProvider } from '@/db/provider';
import type { AppDatabase } from '@/db/types';
import { createTestDb } from '@/tests/helpers/test-db';

/**
 * Renders the given routes inside a DatabaseProvider backed by an in-memory database.
 * The routes are keyed by file path, e.g. `{ index: ..., 'thoughts/new': ... }`.
 */
export async function renderWithDb(
  routes: Record<string, ComponentType>,
  options: { db?: AppDatabase; initialUrl?: string } = {},
) {
  const db = options.db ?? createTestDb();

  function Layout() {
    return (
      <DatabaseProvider db={db}>
        <Stack screenOptions={{ headerShown: false }} />
      </DatabaseProvider>
    );
  }

  const result = await renderRouter(
    { _layout: Layout, ...routes },
    { initialUrl: options.initialUrl },
  );
  return { db, ...result };
}

// Router tests run on fake timers, so the user-event clock has to advance with them.
export const newUser = () => userEvent.setup({ advanceTimers: jest.advanceTimersByTime });
