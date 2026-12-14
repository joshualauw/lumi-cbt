# Architecture

> Lumi is a personal, offline mobile app. Domain: `GLOSSARY.md`. Behavior: specs (`openspec/`).

## Overview

| | |
|---|---|
| Product | Mobile app, single user, no backend |
| Platforms | Android for v1 (iOS later; same Flutter codebase) |
| Stack | Dart, Flutter |
| Constraints | Offline only, solo builder who knows Flutter, deadline next month, low-config choices preferred |

## Libraries

| Role | Library | Why |
|---|---|---|
| Framework | Flutter (stable), Material 3 | Builder knows it; strong custom interaction and animation |
| Language | Dart, strict analysis (`strict-casts`, `strict-inference`, `strict-raw-types`) | Types shared between schema, queries and UI |
| Navigation | `go_router` | Official, declarative routes |
| Data / ORM | Drift + `drift_dev` | Typed queries, migrations and reactive streams |
| Storage engine | SQLite via Drift (`drift_flutter`) | SQLite on device; runs on Android and later iOS |
| Files | `file_picker` ^13.6 | Android's own save and open dialogs for Backup and PDF export files: no storage permission, no manifest change. Static calls `FilePicker.saveFile` and `FilePicker.pickFile`; the file is held in memory, fine for one person's data |
| PDF export | `pdf` ^3.13.1 | Pure-Dart offline PDF generation (no native plugins or print spooler); outputs bytes directly to `FilePicker.saveFile` using bundled Unicode TTF fonts under `assets/fonts/` |
| App metadata | `package_info_plus` | Reads the installed app version from platform metadata at runtime without hard-coding |
| Validation | Plain Dart validators on form fields, no package | Forms are small; fewer dependencies (`Decided by Claude`) |
| State | `flutter_riverpod` over Drift streams | User's choice; hands the database and live queries to screens without a global store |
| UI | Flutter Material 3 from `material_ui` (Flutter 3.50's first-party Material package), `ColorScheme.fromSeed`; no third-party UI package | Cohesive components out of the box; fewer dependencies |
| Testing | `flutter_test` (unit and widget), Drift in-memory database for data-layer tests. Widget tests use a real in-memory database through `tester.runAsync`, settle with fixed fake time (never `pumpAndSettle` while a spinner can show), and unmount then pump before closing the database; theme guard tests in `test/theme/` (no hard-coded colors outside `lib/theme/`, fixed-color contrast >= 3:1); `test/helpers/mockup_harness.dart` renders UI mockup PNGs via `flutter_test` goldens | Flutter defaults; in-memory database needs no extra package; the three rules stop Drift tests from hanging |
| E2E | Maestro (not installed) | Agreed earlier; only on request or before a release |
| Tooling | `pub`, `flutter_lints`, `dart format`, `build_runner` (runs `drift_dev`; generated `*.g.dart` files are committed), `flutter_launcher_icons`, `flutter_native_splash` | Flutter defaults; one package manager, one formatter; committed generated code lets a fresh clone run tests without codegen (`Decided by Claude`); dev-only generators for Android launcher icons and Light/Dark native splash resources |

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
├── assets/           # app icon, splash assets, and bundled PDF fonts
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

## Storage

| | |
|---|---|
| Engine | SQLite via Drift |
| Location | On-device only |
| Access | Drift (typed queries, streams) |
| Migrations | Drift schema versions with generated step migrations; snapshots written to `drift_schemas/` by `drift_dev make-migrations`; applied on database open through `MigrationStrategy` |
| Sensitive data | Personal, sensitive data. Stay on the phone, no network calls, no analytics. Encryption at rest: not needed, plain SQLite (`Decided by user`) |
| Sync / backup | No sync. Android auto-backup disabled (`android:allowBackup="false"`) so data never goes to cloud backup. Backup is a manual JSON file the user exports and imports; import replaces everything, never merges. Readable export is an offline PDF generated on-device and saved via the same file picker (not re-importable). Device-local preferences live in a key-value `app_settings` table that is excluded from backup/import and kept on full data wipe |

## Deployment

| | |
|---|---|
| Target | Sideloaded Android `.apk`; no store release |
| Environments | Debug (`com.joshualauw.lumi_cbt.debug`, label `Lumi CBT Dev`) and release (`com.joshualauw.lumi_cbt`, label `Lumi CBT`) install side by side on the same device |
| Signing | Local gitignored `android/lumi-release.jks` + `android/key.properties` (template at `android/key.properties.example`), loaded by `android/app/build.gradle.kts` |
| Build & release | `flutter build apk --release` (`Decided by Claude`). Android NDK is pinned to the installed 30.0.16248370 in `android/app/build.gradle.kts` (newer than the 28.2 the `jni` plugins ask for), because Flutter's default 28.2 cannot be auto-installed |
| Versioning | Semantic version in `pubspec.yaml` (`version:`), bumped by hand per build |
| Monitoring | Deferred |

## UI

| | |
|---|---|
| Look & feel | Matte green, calm, not childish (`Decided by Claude` from the glossary's Why) |
| Color | Dark matte green seed, `#3F6148` (darker than the earlier `#4F7355`), feeding Material 3 light and dark `ColorScheme`s; tokens and fixed colors live in `lib/theme/` (no hard-coded colors elsewhere, enforced by a guard test) |
| Type & spacing | System font, spacing scale in `lib/theme/` |
| Areas | Top-level areas in a bottom bar, each a shell branch |
| Components | Material 3 widgets; custom widgets where a screen needs bespoke interaction |
| Accessibility | 48dp touch targets (48 high, at least 40 wide only where a row of targets cannot fit), 4.5:1 text contrast, labels on inputs and buttons |

## Open

| Item | Status | Needs |
|---|---|---|
| iOS support | Deferred | A reason to run on iPhone |
| E2E journey file format | Deferred | First journey to write (soon) |
| Exact green palette | Open | Seed `#3F6148` is provisional; confirm in a design pass |

Not yet covered: error handling, privacy/security (lock screen), CI/CD, observability.
