import { Stack } from 'expo-router';

import { MigrationGate } from '@/db/migration-gate';

export default function RootLayout() {
  return (
    <MigrationGate>
      <Stack screenOptions={{ headerShown: false }} />
    </MigrationGate>
  );
}
