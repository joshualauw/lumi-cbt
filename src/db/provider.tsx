import { createContext, useCallback, useContext, useMemo, useState } from 'react';
import type { ReactNode } from 'react';

import type { AppDatabase } from './types';

type DatabaseContextValue = {
  db: AppDatabase;
  // Bumps whenever data changes; screens that read data depend on it to re-read.
  version: number;
  notifyChanged: () => void;
};

const DatabaseContext = createContext<DatabaseContextValue | null>(null);

/** Gives screens the database and a way to refresh after a change. Tests pass an in-memory database. */
export function DatabaseProvider({ db, children }: { db: AppDatabase; children: ReactNode }) {
  const [version, setVersion] = useState(0);
  const notifyChanged = useCallback(() => setVersion((current) => current + 1), []);
  const value = useMemo(() => ({ db, version, notifyChanged }), [db, version, notifyChanged]);

  return <DatabaseContext.Provider value={value}>{children}</DatabaseContext.Provider>;
}

export function useDb(): DatabaseContextValue {
  const value = useContext(DatabaseContext);
  if (!value) {
    throw new Error('useDb must be used inside a DatabaseProvider');
  }
  return value;
}
