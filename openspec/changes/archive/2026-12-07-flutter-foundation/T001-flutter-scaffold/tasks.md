# Tasks

T001 is tooling; it adds no spec behavior, so it has no scenario codes. Its one test only proves the test setup works. Nothing is committed unless the user asks.

## 1. Keep a reference, then clear the Expo app

- [x] 1.1 [feat] With the user's go-ahead, run `git worktree add ../lumi-cbt-expo dev`; verify `git worktree list` shows it and `../lumi-cbt-expo/package.json` exists
- [x] 1.2 [refactor] Delete the Expo app from the working tree (`src/`, `package.json`, `package-lock.json`, `app.json`, `tsconfig.json`, `babel.config.js`, `metro.config.js`, `eslint.config.js`, `.prettierrc.json`, `drizzle.config.ts`, `node_modules/`, `.expo/`), keeping docs, `openspec/`, `.claude/`, `.agents/`, `AGENTS.md`, `assets/` and `CBT_Printed_Version.pdf`; verify `git status` lists only those deletions and `../lumi-cbt-expo` still has the files

## 2. Create the Flutter project

- [x] 2.1 [feat] Run `flutter create --project-name lumi_cbt --platforms android .` at the repo root; verify `pubspec.yaml` and `android/` exist, existing docs, `openspec/`, `.claude/`, `.agents/` and `AGENTS.md` are unchanged in `git status`, merge `.gitignore` by hand (Node entries out, Flutter and Dart entries in) and delete the generated `README.md`
- [x] 2.2 [feat] Set `version: 0.1.0+1` in `pubspec.yaml` and replace the generated counter demo (`lib/main.dart`, `test/widget_test.dart`) with a minimal `main.dart` that runs an empty `MaterialApp`; verify `flutter analyze` passes
- [x] 2.3 [feat] Write `analysis_options.yaml` to include `flutter_lints` and turn on `strict-casts`, `strict-inference` and `strict-raw-types`; verify `flutter analyze` passes
- [x] 2.4 [feat] Create `lib/app`, `lib/features`, `lib/db`, `lib/shared` and `lib/theme` with `.gitkeep`; verify the tree matches the Structure section of `ARCHITECTURE.md`
- [x] 2.5 [test] Add one trivial passing test, `test/smoke_test.dart`, that proves the runner works (T003 deletes it once real tests exist); verify `flutter test` passes

## 3. Dependencies and Android config

- [x] 3.1 [feat] Run `flutter pub add flutter_riverpod go_router drift drift_flutter` and `flutter pub add --dev drift_dev build_runner`; verify `flutter pub get` succeeds and `flutter analyze` still passes
- [x] 3.2 [feat] Set `android:allowBackup="false"` on the `<application>` element in `android/app/src/main/AndroidManifest.xml`; verify with a search of the manifest and that `flutter build apk --debug` still succeeds
- [x] 3.3 [feat] Build the debug APK; verify `flutter build apk --debug` finishes and reports the APK path (running it on the user's device or emulator is the user's own manual test)
