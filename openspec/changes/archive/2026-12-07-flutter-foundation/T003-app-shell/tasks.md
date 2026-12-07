# Tasks

Scenario codes come from the existing `app-navigation` spec (`openspec/specs/app-navigation/spec.md`), because this change rebuilds that behavior and adds no spec delta. AN-007 does not exist in the spec, so no task covers it.

## 1. Placeholder screens

- [x] 1.1 [feat] Add `ThoughtsScreen` in `lib/features/thoughts/screens/` and `ExercisesScreen` in `lib/features/exercises/screens/`, each a centered text of its area name with no app bar, plus an empty `widgets/` folder with `.gitkeep` in each feature; verify `flutter analyze` passes
- [x] 1.2 [test] Add `test/features/exercises/screens/exercises_screen_test.dart`: the screen shows the name Exercises and no other text or user data; verify `flutter test` passes for it (covers AN-008)

## 2. Database gate

- [x] 2.1 [feat] Add `DatabaseGate` in `lib/app/database_gate.dart`: progress indicator while `databaseReadyProvider` loads, a short error message if it fails, the child once it completes; verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/app/database_gate_test.dart` covering loading, failure and success with overridden providers; verify `flutter test` passes for it (no scenario codes; startup behavior is not in the spec)

## 3. Shell and entry point

- [x] 3.1 [feat] Add `buildRouter()` in `lib/app/router.dart` (`StatefulShellRoute.indexedStack`, branches `/thoughts` and `/exercises`, `initialLocation` `/thoughts`) and `AppShell` in `lib/app/app_shell.dart` (`Scaffold` with a Material 3 `NavigationBar`, destinations Thoughts and Exercises with icons); verify `flutter analyze` passes
- [x] 3.2 [feat] Add `LumiApp` in `lib/app/lumi_app.dart` (`MaterialApp.router`, `buildAppTheme()`, the router, wrapped in `DatabaseGate`) and make `lib/main.dart` run it inside a `ProviderScope`; verify `flutter analyze` passes and `flutter build apk --debug` succeeds
- [x] 3.3 [test] Add `test/app/app_shell_test.dart`: the bar shows Thoughts and Exercises, and stays visible on both areas; verify tests pass (covers AN-001, AN-004)
- [x] 3.4 [test] Extend it: tapping Exercises shows the Exercises area marked selected, tapping Thoughts returns to Thoughts marked selected; verify tests pass (covers AN-002, AN-003)
- [x] 3.5 [test] Extend it: a fresh start shows Thoughts selected, and starting a new app instance after leaving on Exercises shows Thoughts again; verify tests pass (covers AN-005, AN-006)
- [x] 3.6 [refactor] Delete `test/smoke_test.dart` from T001 now that real tests exist; verify `flutter test` passes

## 4. Integration

- [x] 4.1 [test] Run `flutter analyze`, `flutter test` and `flutter build apk --debug` together; verify all three finish with no errors (running the app on the user's device or emulator is the user's own manual test)
