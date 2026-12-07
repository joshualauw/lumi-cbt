---
status: done
depends_on: []
---

# Design

## Context

The repo root holds the Expo app (tracked: `src/`, `package.json`, `package-lock.json`, `app.json`, `tsconfig.json`, `babel.config.js`, `metro.config.js`, `eslint.config.js`, `.prettierrc.json`, `drizzle.config.ts`; untracked: `node_modules/`, `.expo/`) next to docs, `openspec/`, `.claude/`, `.agents/`, `AGENTS.md`, `assets/images/` and `CBT_Printed_Version.pdf`. Work happens on `experiment/flutter`. Stack and layout are fixed by `ARCHITECTURE.md`. The user's Flutter (stable 3.50.2) and Android toolchain pass `flutter doctor`. See `proposal.md` for why.

## Goals / Non-Goals

**Goals:**
- A Flutter project named `lumi_cbt` at the repo root, Android only, laid out as in `ARCHITECTURE.md`.
- `flutter analyze` and `flutter test` pass, and a debug APK builds.
- The old app is out of the working tree but one command away for reference.

**Non-Goals:**
- No theme, database or navigation (T002, T003).
- No release signing, application ID, launcher icon or splash.
- No iOS platform folder (added later with `flutter create --platforms ios .`).

## Decisions

- **Reference the old app through a second checkout of `dev`.** `git worktree add ../lumi-cbt-expo dev` gives a read-only reference in a sibling folder, openable in a second VS Code window. It needs the user's go-ahead before running. Alternative: `git show dev:<path>` per file; rejected as clumsy for comparing whole screens.
- **Delete the Expo app from this branch, not move it.** `dev` already has every file, so a `legacy/` copy would only clutter the tree. Nothing is staged or committed.
- **Create in place, Android only.** `flutter create --project-name lumi_cbt --platforms android .` at the repo root, because the folder name `lumi-cbt` is not a valid Dart package name. Alternative: scaffold in a scratch folder and copy in (the Expo approach); rejected because `flutter create .` already handles a non-empty folder, and its output is checked afterwards.
- **Guard existing files.** After `flutter create`, confirm the docs, `openspec/`, `.claude/`, `.agents/` and `AGENTS.md` are unchanged, merge `.gitignore` by hand (Node entries out, Flutter and Dart entries in) and delete the generated `README.md` and demo code.
- **Application ID stays the generated default** (`com.example.lumi_cbt`). `ARCHITECTURE.md` lists the Android application ID as TBD before the first release build. Not a deviation.
- **Version `0.1.0+1`** in `pubspec.yaml`, in line with semantic versioning bumped by hand.
- **Strict analysis:** `analysis_options.yaml` includes `flutter_lints` and enables `strict-casts`, `strict-inference` and `strict-raw-types`, as `ARCHITECTURE.md` says.
- **Folders** `lib/app`, `lib/features`, `lib/db`, `lib/shared`, `lib/theme` are created with `.gitkeep`; `lib/main.dart` stays at the `lib/` root as Flutter requires. `test/` mirrors `lib/`.
- **Dependencies added now:** `flutter_riverpod`, `go_router`, `drift`, `drift_flutter`; dev: `drift_dev`, `build_runner`. Added by `flutter pub add` so versions are current. No validation package, no UI package.
- **`allowBackup="false"`** on the `<application>` element in `android/app/src/main/AndroidManifest.xml`. This also stops Android's device-to-device transfer of app data, which is acceptable because backup is a future manual export.
- **Material comes from `material_ui`.** With Flutter 3.50 the generated project depends on the first-party `material_ui` package and imports `package:material_ui/material_ui.dart` for Material widgets. It is Flutter's own Material 3, not a third-party UI library, so the "no extra UI package" row in `ARCHITECTURE.md` still holds in spirit, but the dependency exists and is kept. Worth a mention in the UI row at archive. `cupertino_icons` is removed (Android only, unused).
- **`.gitignore` merge:** the old file marked `/android` and `/ios` as generated (Expo). They are source now, so those lines are dropped; `android/local.properties`, `key.properties` and keystores stay ignored.
- **Extra Expo leftovers removed:** `.prettierignore` and `expo-env.d.ts` were not in the original delete list but belong to the Expo setup.
- **NDK pinned to the installed 27.1.12297006.** Flutter's default NDK (28.2.13676358) could not be auto-installed ("Package ndk not found" from the SDK manager, now replaced by the Android CLI), so `android/app/build.gradle.kts` sets `ndkVersion = "27.1.12297006"`. The debug build succeeds, but Gradle warns that the `jni` and `jni_flutter` plugins prefer 28.2. To remove the warning, install NDK 28.2 from Android Studio's SDK Manager and revert the line to `flutter.ndkVersion`. Not a deviation from `ARCHITECTURE.md`.
- **Android label** is `lumi-cbt` (the app name in `ARCHITECTURE.md`), not the generated `lumi_cbt`.
- **One trivial test** (`test/smoke_test.dart`) proves the test runner works; T003 removes it once real tests exist.

## Risks / Trade-offs

- [`flutter create .` in a non-empty folder overwrites or adds files] → check `git status` right after; restore anything that is not a generated Flutter file; merge `.gitignore` by hand.
- [First Gradle build is slow and downloads a lot, and can fail on JDK or Android Gradle plugin mismatches] → run `flutter build apk --debug` as its own task and fix toolchain errors there; the user's `flutter doctor` is already green.
- [The default `com.example` application ID is forgotten before release] → listed as TBD in `ARCHITECTURE.md` Open; a release change picks the real ID.
- [Deleting the Expo app removes the working reference] → the `dev` worktree is the first task, done before any deletion.
