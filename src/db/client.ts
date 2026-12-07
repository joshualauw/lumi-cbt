import { drizzle } from 'drizzle-orm/expo-sqlite';
import { openDatabaseSync } from 'expo-sqlite';

import * as schema from './schema';

// A name unique to this project: Expo Go keeps one storage area per account and app slug, so
// another project with the same slug and a generic name like `lumi.db` would share this file.
export const DATABASE_NAME = 'lumi-cbt-app.db';

const sqlite = openDatabaseSync(DATABASE_NAME);

// SQLite ignores foreign keys unless this is on; deleting a thought relies on it
// to remove that thought's belief ratings.
sqlite.execSync('PRAGMA foreign_keys = ON');

export const db = drizzle(sqlite, { schema });
