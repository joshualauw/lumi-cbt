import { useMigrations } from 'drizzle-orm/expo-sqlite/migrator';
import type { ReactNode } from 'react';
import { Text, View } from 'react-native';

import { db } from './client';
import migrations from './migrations/migrations';

/**
 * Applies pending database migrations and renders `children` only once they
 * have finished. If a migration fails, shows the error instead of the app.
 */
export function MigrationGate({ children }: { children: ReactNode }) {
  const { success, error } = useMigrations(db, migrations);

  if (error) {
    return (
      <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', padding: 16 }}>
        <Text>Database error: {error.message}</Text>
        {/* Drizzle wraps the real SQLite error in `cause`; without it the message hides the reason. */}
        {error.cause instanceof Error ? <Text>Cause: {error.cause.message}</Text> : null}
      </View>
    );
  }

  if (!success) {
    return null;
  }

  return <>{children}</>;
}
