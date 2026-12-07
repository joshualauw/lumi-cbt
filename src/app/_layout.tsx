import { Stack } from 'expo-router';

import { db } from '@/db/client';
import { MigrationGate } from '@/db/migration-gate';
import { DatabaseProvider } from '@/db/provider';

export default function RootLayout() {
  return (
    <MigrationGate>
      <DatabaseProvider db={db}>
        <Stack screenOptions={{ headerShown: false }} />
      </DatabaseProvider>
    </MigrationGate>
  );
}
