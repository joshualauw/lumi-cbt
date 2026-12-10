---
status: done
depends_on: []
---

# Design

## Context

Drift on SQLite at schema version 10, step migrations generated from `drift_schemas/` snapshots; each table has a DAO under `lib/db/daos/` (see `SupplementItemsDao`). `BackupDao.readAll`, `replaceAll` and `deleteAll` name their tables one by one, so a table they do not name is never exported, replaced or deleted. `databaseProvider` and `databaseReadyProvider` live in `lib/db/database_provider.dart`; settings providers live in `lib/features/settings/providers/`. See proposal.md and the specs `app-theme` (AT-007 to AT-009), `data-backup` (DB-055, DB-056) and `delete-everything` (DV-014).

## Goals / Non-Goals

**Goals:**
- A place to keep small preferences of this phone, and the theme choice stored in it with its reader.

**Non-Goals:**
- No UI, no theme wiring (T003, T004), and no other setting.

## Decisions

- **Table `app_settings`** (`lib/db/tables/app_settings.dart`, class `AppSettings`, row `AppSetting`): `key` (text, primary key), `value` (text), `updated_at` (epoch milliseconds). A key-value table, because the settings are few and unrelated and each new one should cost no migration. If Drift rejects `key` as a column name, the column is named `setting`; nothing else changes.
- **Schema 11.** `from10To11` creates the table. Run `make-migrations` for the snapshot and the generated steps, and commit them as before.
- **`AppSettingsDao`** (`lib/db/daos/`): `watchSetting(key)` streams the stored value or null, and `saveSetting(key, value, {now})` upserts it and sets `updated_at`.
- **Not in the backup, not deleted.** `BackupDao` is not edited: it names its tables, so `app_settings` is never read, replaced or deleted (DB-055, DB-056, DV-014). Tests prove it rather than rely on that.
- **Theme choice logic** (`lib/features/settings/logic/theme_choice.dart`): the key `theme_mode`; `themeModeFromStored(String?)` returns `ThemeMode.light` for `light`, `ThemeMode.dark` for `dark`, and `ThemeMode.system` for `system`, null or anything else (AT-009); `storedThemeMode(ThemeMode)` is its inverse; `themeChoiceLabel(ThemeMode)` returns "System default", "Light" or "Dark" for the UI.
- **Providers** (`lib/features/settings/providers/theme_providers.dart`): `appSettingsDaoProvider`, and `themeModeProvider`, a `StreamProvider<ThemeMode>` that first waits for `databaseReadyProvider.future` and then maps `watchSetting('theme_mode')` through `themeModeFromStored`. Waiting makes the provider safe to read in the app root before the database is open. `setThemeMode(ref, mode)` saves the choice.
- **No deviation from ARCHITECTURE.md**, except that the Storage row will name the new table at archive.

## Risks / Trade-offs

- [A key-value table has no types] → Values are strings read through one small function per setting, with a safe default for anything unknown.
- [Someone later adds the table to `BackupDao` by mistake] → The tests for DB-055, DB-056 and DV-014 fail if the choice is exported, replaced or deleted.
