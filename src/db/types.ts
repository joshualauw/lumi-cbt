import type { BaseSQLiteDatabase } from 'drizzle-orm/sqlite-core';

import type * as schema from './schema';

// A synchronous Drizzle SQLite database. Both the app (expo-sqlite) and the
// tests (better-sqlite3) fit this type, so data access can be written once.
export type AppDatabase = BaseSQLiteDatabase<'sync', unknown, typeof schema>;
