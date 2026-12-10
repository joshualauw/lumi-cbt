---
status: done
depends_on: []
---

# Design

## Context

`buildRouter()` in `lib/app/router.dart` returns a `GoRouter` with `initialLocation: '/thoughts'` and a five-branch `StatefulShellRoute`: Thoughts, Exercises, Diary, Supplements, Settings. `ThoughtsTestApp` and `DiaryTestApp` call `buildRouter()` and then wait for the first frame, so the 28 test files that use them start on Thoughts without saying so. `test/app/app_shell_test.dart` pumps the real `LumiApp`. See proposal.md and the spec `app-navigation` (AN-005, AN-006, AN-014, AN-015).

## Goals / Non-Goals

**Goals:**
- The app starts on the Diary, with Diary marked in the bar, and nothing else about navigation changes.

**Non-Goals:**
- No change to the bar's order, to what the Diary shows, or to how the Diary picks its first day.

## Decisions

- **`buildRouter({String initialLocation = '/diary'})`** takes the start as a parameter whose default is the real one. The router itself stays one line different from today.
- **The two test helpers pass `initialLocation: '/thoughts'`**, so the 28 files keep their implicit start and need no edit. `ThoughtsTestApp.pump` and `DiaryTestApp.pump` gain no new parameter; this is one argument in each.
- **The real default is covered by `app_shell_test.dart`**, which builds `LumiApp` with the real router: it asserts the Diary screen is shown and Diary is marked selected (AN-005), and that Thoughts is one tap away (AN-014). The existing bar-order test covers AN-015.
- **Existing app-shell tests** that assume a start on Thoughts are updated to say what they mean: they either tap Thoughts first or assert the new start.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [A test that relied on starting on Thoughts fails in an unexpected way] → The helpers keep their old start, so only the app-shell tests and the new real-default test see the change.
