import { drizzle } from 'drizzle-orm/expo-sqlite';
import { openDatabaseSync } from 'expo-sqlite';

export const DATABASE_NAME = 'lumi.db';

const sqlite = openDatabaseSync(DATABASE_NAME);

// Once `schema.ts` has tables, pass them here: drizzle(sqlite, { schema }).
export const db = drizzle(sqlite);
