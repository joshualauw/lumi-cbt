---
status: done
depends_on: [T001]
---

# Design

## Context

After T001 there is a running Flutter project with the folder layout and dependencies but no theme or data layer. There are no domain tables yet; the thought table returns with `flutter-thoughts`. The old app proved its migrator with a no-op baseline migration; this ticket proves the equivalent for Drift. See `proposal.md` for why, and `ARCHITECTURE.md` for the Storage and UI foundations.

## Goals / Non-Goals

**Goals:**
- One place (`lib/theme/`) defines the Material 3 look, so changing the green touches one file.
- The database opens through Riverpod, runs its schema setup, and can be replaced in tests with an in-memory one.
- The migration pipeline is proven now, not at the first table.

**Non-Goals:**
- No tables, DAOs or domain providers.
- No dark theme, custom font or component theming beyond what the shell needs.
- No encryption (decided against in `ARCHITECTURE.md`).

## Decisions

- **Theme:** `buildAppTheme()` in `lib/theme/app_theme.dart` returns `ThemeData` with `useMaterial3: true` and `ColorScheme.fromSeed(seedColor: Color(0xFF3F6148))`, light only. Alternative: hand-written color tokens as in the Expo app; rejected because `ARCHITECTURE.md` chose a seeded scheme, which keeps every M3 component consistent for free.
- **Spacing:** `lib/theme/spacing.dart` holds a small scale (4, 8, 12, 16, 24, 32) as constants. Type uses the M3 text theme with the system font, so there is no type file until an override is needed.
- **Matte feel:** if the default seeded scheme looks too saturated for "dark matte green", switch to a lower-chroma scheme variant; this is a one-line change in `app_theme.dart`.
- **Database class:** `AppDatabase` in `lib/db/app_database.dart` with `@DriftDatabase(tables: [])`, `schemaVersion` 1 and a `MigrationStrategy` whose `onCreate` calls `createAll()`. Its constructor takes a `QueryExecutor` so tests pass `NativeDatabase.memory()`; the app uses `driftDatabase(name: 'lumi')` from `drift_flutter`. All queries will live in DAOs under `lib/db/` (per `ARCHITECTURE.md`).
- **Generated code is committed** (`*.g.dart`), so a fresh clone runs `flutter test` without `build_runner`. Alternative: git-ignore it; rejected as extra friction for a solo project.
- **Schema snapshot:** record version 1 with `drift_dev`'s migration tooling (`make-migrations` or `schema dump`, whichever the installed version provides) into a `drift_schemas/` folder, so later versions get generated step migrations as `ARCHITECTURE.md` says. If the tool refuses an empty schema, defer the snapshot to the first table and say so under this ticket's Decisions at apply time.
- **Snapshot done at apply time:** `make-migrations` needs a `build.yaml` pointing at the database (`lib/db/app_database.dart`), `schema_dir: drift_schemas/` and `test_dir: test/drift/`. It accepted the empty schema and wrote `drift_schemas/default/drift_schema_v1.json`, so nothing is deferred. It generated no steps file or test helpers yet; those appear when the schema reaches version 2. `**/*.g.dart` is excluded from analysis.
- **Riverpod:** `databaseProvider` in `lib/db/database_provider.dart` creates the database and closes it on dispose. `databaseReadyProvider` is a `FutureProvider` that runs `SELECT 1` through the database, forcing the open and migration at startup; T003 gates the UI on it. Tests override `databaseProvider`.
- **Tests live in `test/db/` and `test/theme/`**, mirroring `lib/`. No spec scenarios apply (tooling, no behavior), so these tests carry no scenario codes.

## Risks / Trade-offs

- [Drift opens lazily, so a broken migration only shows on first query] → `databaseReadyProvider` forces a query at startup, and a test opens an in-memory database and runs it.
- [`drift_dev` migration tooling differs between versions, and an empty schema may be an edge case] → check the installed version's docs at apply time; the fallback above defers only the snapshot.
- [Seeded scheme may not look "matte" enough] → palette stays provisional in `ARCHITECTURE.md` Open; one-line variant change, confirmed on a device.
- [Committed generated files go stale] → a task regenerates them and `flutter analyze` plus the tests catch drift between schema and generated code.

## Open Questions

- Which scheme variant gives the best matte look (decide by eye on the device in a later design pass; does not change specs or tasks).
