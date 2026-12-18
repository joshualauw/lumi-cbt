# Architecture

> Lumi is a personal, offline mobile app. Domain: `GLOSSARY.md`. Behavior: specs (`openspec/`).

## Overview

| | |
|---|---|
| Product | Mobile app, single user, no backend |
| Platforms | Android for v1 (iOS later; same Flutter codebase) |
| Stack | Dart, Flutter |
| Constraints | Offline only, solo builder who knows Flutter, deadline next month, low-config choices preferred |

## Capabilities

### Framework
- **Library:** Flutter (stable), Material 3
- **Docs:** `flutter_dart-mcp-server`, https://docs.flutter.dev/
- **Why:** Builder knows it; strong custom interaction and animation

### Language
- **Library:** Dart, strict analysis (`strict-casts`, `strict-inference`, `strict-raw-types`)
- **Docs:** `flutter_dart-mcp-server`, https://dart.dev/docs
- **Why:** Types shared between schema, queries and UI

### Navigation
- **Library:** `go_router`
- **Docs:** `context7_context7`, https://pub.dev/packages/go_router
- **Why:** Official, declarative routes

### Storage
- **Library:** Drift + `drift_dev`, SQLite via `drift_flutter`
- **Docs:** `context7_context7`, https://drift.simonbinder.eu/, https://pub.dev/packages/drift_flutter
- **Why:** Typed queries, migrations, and reactive streams on device; runs on Android and later iOS
- **Strategy:**
  - Engine & location: SQLite on-device only
  - Access: Drift (typed queries, streams)
  - Migrations: Drift schema versions with generated step migrations; snapshots written to `drift_schemas/` by `drift_dev make-migrations`; applied on database open through `MigrationStrategy`
  - Sensitive data: Personal, sensitive data. Stay on the phone, no network calls, no analytics. Encryption at rest: not needed, plain SQLite (`Decided by user`)
  - Sync / backup: No sync. Android auto-backup disabled (`android:allowBackup="false"`) so data never goes to cloud backup. Backup is a manual JSON file the user exports and imports; import replaces everything, never merges. Device-local preferences live in a key-value `app_settings` table that is excluded from backup/import and kept on full data wipe. Readable export file for sharing: Deferred

### Files
- **Library:** `file_picker` ^13.6
- **Docs:** `context7_context7`, https://pub.dev/packages/file_picker
- **Why:** Android's own save and open dialogs for the Backup file: no storage permission, no manifest change
- **Strategy:**
  - Calls: Static calls `FilePicker.saveFile` and `FilePicker.pickFile`; the file is held in memory, fine for one person's data

### App metadata
- **Library:** `package_info_plus`
- **Docs:** `context7_context7`, https://pub.dev/packages/package_info_plus
- **Why:** Reads the installed app version from platform metadata at runtime without hard-coding

### Notifications
- **Library:** `flutter_local_notifications`, `timezone`, `flutter_timezone`
- **Docs:** `context7_context7`, https://pub.dev/packages/flutter_local_notifications, https://pub.dev/packages/timezone, https://pub.dev/packages/flutter_timezone
- **Why:** Exact local scheduled reminders in the device timezone

### Validation
- **Library:** Plain Dart validators on form fields, no package
- **Docs:** —
- **Why:** Forms are small; fewer dependencies (`Decided by Claude`)

### State
- **Library:** `flutter_riverpod` over Drift streams
- **Docs:** `context7_context7`, https://riverpod.dev/
- **Why:** User's choice; hands the database and live queries to screens without a global store

### UI
- **Library:** Flutter Material 3 from `material_ui` (Flutter 3.50's first-party Material package), `ColorScheme.fromSeed`; no third-party UI package
- **Docs:** `flutter_dart-mcp-server`, `context7_context7`, https://pub.dev/packages/material_ui
- **Why:** Cohesive components out of the box; fewer dependencies
- **Strategy:**
  - Look & feel: Matte green, calm, not childish (`Decided by Claude` from the glossary's Why)
  - Color: Dark matte green seed, `#3F6148` (darker than the earlier `#4F7355`), feeding Material 3 light and dark `ColorScheme`s; tokens and fixed colors live in `lib/theme/` (no hard-coded colors elsewhere, enforced by a guard test)
  - Type & spacing: System font, spacing scale in `lib/theme/`
  - Areas: Top-level areas in a bottom bar, each a shell branch
  - Components: Material 3 widgets; custom widgets where a screen needs bespoke interaction
  - Accessibility: 48dp touch targets (48 high, at least 40 wide only where a row of targets cannot fit), 4.5:1 text contrast, labels on inputs and buttons

### Testing
- **Library:** `flutter_test` (unit and widget), Drift in-memory database
- **Docs:** `flutter_dart-mcp-server`, https://docs.flutter.dev/testing/overview
- **Why:** Flutter defaults; in-memory database needs no extra package
- **Strategy:**
  - Data & widget tests: Widget tests use a real in-memory database through `tester.runAsync`, settle with fixed fake time (never `pumpAndSettle` while a spinner can show), and unmount then pump before closing the database (the three rules stop Drift tests from hanging)
  - Theme guards: Guard tests in `test/theme/` (no hard-coded colors outside `lib/theme/`, fixed-color contrast >= 3:1)
  - Mockups: `test/helpers/mockup_harness.dart` renders UI mockup PNGs via `flutter_test` goldens

### E2E
- **Library:** Maestro (not installed)
- **Docs:** `context7_context7`, https://docs.maestro.dev/
- **Why:** Agreed earlier; only on request or before a release

### Tooling
- **Library:** `pub`, `flutter_lints`, `dart format`, `build_runner` (`drift_dev`), `flutter_launcher_icons`, `flutter_native_splash`
- **Docs:** `flutter_dart-mcp-server`, https://dart.dev/tools/pub/cmd, https://pub.dev/packages/flutter_lints, https://dart.dev/tools/dart-format, https://pub.dev/packages/build_runner, https://pub.dev/packages/flutter_launcher_icons, https://pub.dev/packages/flutter_native_splash
- **Why:** Flutter defaults; one package manager, one formatter; committed `*.g.dart` lets a fresh clone run tests without codegen (`Decided by Claude`); dev-only generators for Android launcher icons and Light/Dark native splash resources

### Deployment
- **Library:** Android Gradle / `flutter build apk --release`
- **Docs:** `android-cli`, https://docs.flutter.dev/deployment/android
- **Why:** Local release builds for sideloaded Android distribution (`Decided by Claude`)
- **Strategy:**
  - Target: Sideloaded Android `.apk`; no store release
  - Environments: Debug (`com.joshualauw.lumi_cbt.debug`, label `Lumi CBT Dev`) and release (`com.joshualauw.lumi_cbt`, label `Lumi CBT`) install side by side on the same device
  - Signing: Local gitignored `android/lumi-release.jks` + `android/key.properties` (template at `android/key.properties.example`), loaded by `android/app/build.gradle.kts`
  - Build & release: `flutter build apk --release` (`Decided by Claude`). Android `compileSdk = 37`, core library desugaring enabled, and NDK pinned to the installed 30.0.16248370 in `android/app/build.gradle.kts`
  - Versioning: Semantic version in `pubspec.yaml` (`version:`), bumped by hand per build
  - Monitoring: Deferred

## Structure

```
lumi-cbt/
├── lib/
│   ├── app/          # app widget, router setup; no feature logic
│   ├── features/     # one folder per feature
│   │   └── <feature>/
│   │       ├── widgets/      # UI pieces used by the feature's screens
│   │       ├── screens/      # screen widgets that routes render
│   │       ├── providers/    # optional; Riverpod providers
│   │       ├── logic/        # optional; pure-Dart helpers (validators, formats)
│   │       └── legacy/       # optional; runtime compatibility / dual-path handlers
│   ├── db/           # Drift tables, DAOs (all queries), database, migrations, legacy/
│   ├── shared/       # widgets and helpers used by 2+ features
│   └── theme/        # color scheme, spacing, type tokens
├── test/             # all non-E2E tests, mirroring the lib/ layout
│   ├── helpers/      # shared test setup, not tests
│   └── drift/        # Drift-generated migration tests
├── assets/           # app icon and splash assets
├── android/          # Android project (manifest, Gradle)
├── drift_schemas/    # Drift schema snapshots, one per schema version
├── build.yaml        # Drift codegen config
├── e2e/              # Maestro flows, one user journey each
├── openspec/         # specs and changes
├── GLOSSARY.md
└── ARCHITECTURE.md
```

| Rule | Decision |
|---|---|
| Organization | By feature, plus small `shared/` (`Decided by Claude`) |
| Feature folders | Every feature has `widgets/` and `screens/`; `providers/`, `logic/`, and `legacy/` only when needed. Queries live in Drift DAOs under `db/`, not in features. No loose files at a feature's top level |
| Legacy code | Compatibility, backfill, retired-key, and dual-path handlers live in a `legacy/` subfolder of the folder that owns them (e.g. `db/legacy/` for storage/backup, `<feature>/legacy/` for feature runtime), never mixed into active files |
| Tests | All non-E2E tests live in `test/`, mirroring the source path (e.g. `test/features/<feature>/screens/`), named `*_test.dart`. Specs are verified by unit or widget tests only, never E2E |
| Naming | Files and folders `snake_case`; classes `PascalCase`; names follow `GLOSSARY.md` terms. App name `lumi-cbt`, Dart package `lumi_cbt` |
| Package layout | Single package, no monorepo |

## Open

| Item | Status | Needs |
|---|---|---|
| iOS support | Deferred | A reason to run on iPhone |
| Readable export (PDF or JSON) | Deferred | Preferred format; whether others view data |
| E2E journey file format | Deferred | First journey to write (soon) |
| Exact green palette | Open | Seed `#3F6148` is provisional; confirm in a design pass |

Not yet covered: error handling, privacy/security (lock screen), CI/CD, observability.
