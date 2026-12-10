# Tasks

## 1. The app opens on the Diary

- [x] 1.1 [feat] Give `buildRouter` an `initialLocation` parameter that defaults to `/diary`, and make `ThoughtsTestApp` and `DiaryTestApp` pass `/thoughts`, so the tests that start on Thoughts keep doing so; build to the mockup's Diary opening frame and verify `flutter analyze` is clean and the existing suite still passes
- [x] 1.2 [test] In `app_shell_test.dart`, with the real default: the app starts on the Diary and Diary is marked selected, restarting after leaving on Exercises shows the Diary again, Thoughts is one tap away, and the bar still lists Thoughts, Exercises, Diary, Supplements and Settings in that order; update any app-shell test that assumed a start on Thoughts; verify the tests pass (covers AN-005, AN-006, AN-014, AN-015)
