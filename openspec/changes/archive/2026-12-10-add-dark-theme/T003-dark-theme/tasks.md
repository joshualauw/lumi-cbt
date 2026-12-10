# Tasks

## 1. The theme

- [x] 1.1 [feat] Give `buildAppTheme` a `brightness` parameter (default light) building the scheme from the same seed, and keep the navigation bar theme on the scheme's `surfaceContainer`; verify analyze is clean and the existing suite still passes
- [x] 1.2 [feat] Add `lib/app/lumi_material_app.dart`, a `ConsumerWidget` building `MaterialApp.router` with `theme`, `darkTheme` and `themeMode` from `themeModeProvider` (System until it has a value), use it in `LumiApp` with the `DatabaseGate` builder, and use it in `ThoughtsTestApp` and `DiaryTestApp`, each with an optional `themeMode` override; verify the app shows the saved theme once the database is ready
- [x] 1.3 [feat] In `app_shell.dart` set `systemNavigationBarIconBrightness` from the active theme: dark icons on a light theme, light icons on a dark theme; verify with the tests in 1.5

## 2. Checking it

- [x] 2.1 [test] Update `app_shell_test.dart` to override `themeModeProvider` with a fixed value, since `LumiApp` now reads it; verify the app-shell tests pass
- [x] 2.2 [test] Theme tests: Light on a dark phone is light, Dark on a light phone is dark, System default follows the phone and turns light when the phone switches while the app is open, a fresh install is System default, a saved Dark choice applies after rebuilding the app over the same database, and the layout and sizes are the same in both themes; verify the tests pass (covers AT-001, AT-003, AT-004, AT-005, AT-006, AT-007, AT-008)
- [x] 2.3 [test] The system bar follows the theme: the overlay style's navigation bar icons are dark in the light theme and light in the dark theme; verify the tests pass (covers AT-010, AT-011)
- [x] 2.4 [test] Dark pass: pump the Diary, a thought's detail, a Detective form, Settings, and an intro sheet and a dialog over a screen under the dark theme, and assert no exception, a dark brightness and that key text and icons use the dark scheme's `onSurface` and `primary`; verify the tests pass (covers AT-002)
