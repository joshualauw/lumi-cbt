# Tasks

Scenario codes come from the existing `thought-list` and `thought-capture` specs (no spec delta in this change). TC-014 is covered in T001.

## 1. Thoughts list

- [x] 1.1 [feat] Add `ThoughtRow` in `lib/features/thoughts/widgets/` (anxious thought on two lines with ellipsis, situation on one line, short date, current rating badge, tappable at 48dp or more, one combined semantic label); verify `flutter analyze` passes
- [x] 1.2 [feat] Replace the placeholder in `lib/features/thoughts/screens/thoughts_screen.dart` with the real screen: app bar "Thoughts", the list from `thoughtsProvider` (loading and error states included), the empty-state message ("No thoughts yet. When one comes up, tap the + button and write it down."), and a plus-only floating button named "New thought" (its tooltip), shown with and without thoughts, that opens `/thoughts/new`; verify `flutter analyze` passes
- [x] 1.3 [test] Add `test/features/thoughts/screens/thoughts_list_test.dart` with seeded thoughts: a row shows anxious thought, situation, date and rating, the later thought is listed first, long text is cut to two lines, a thought with two ratings shows the latest; verify tests pass (covers TL-001, TL-002, TL-003, TL-004)
- [x] 1.4 [test] Extend it: with no thoughts the message and the New thought button (found by its tooltip) show, saving the first thought replaces the message with the list, and tapping the New thought button opens the capture form from a list with thoughts and from an empty list; verify tests pass (covers TL-005, TL-006, TL-007, TL-008)

## 2. Detail and delete

- [x] 2.1 [feat] Add `ThoughtDetailScreen` in `lib/features/thoughts/screens/` and the top-level route `/thoughts/:id` (declared after `/thoughts/new`): back arrow, situation, anxious thought, belief rating "N / 10", full capture date, Edit (opens the edit route) and Delete; verify `flutter analyze` passes
- [x] 2.2 [feat] Make Delete ask first with a dialog ("Delete this thought?", "Its ratings are deleted too. This cannot be undone.", Cancel and Delete); confirming deletes through the DAO, and the detail leaves when its thought is gone (also for an unknown id); verify `flutter analyze` passes
- [x] 2.3 [test] Add `test/features/thoughts/screens/thought_detail_test.dart`: tapping a row opens the detail with all four fields plus Edit and Delete, leaving shows the list again, confirming Delete removes the thought from the list, cancelling keeps it; verify tests pass (covers TL-009, TL-010, TC-012, TC-013)

## 3. Shell and integration

- [x] 3.1 [refactor] Update `test/app/app_shell_test.dart` to override `thoughtsProvider` with an empty list (these tests are about navigation and need no real data) so the real Thoughts screen builds without a database; verify its existing scenarios still pass (covers AN-001, AN-002, AN-003, AN-004, AN-005, AN-006)
- [x] 3.2 [test] Run `flutter analyze`, `flutter test` and `flutter build apk --debug` together; verify all three finish with no errors (running the app on the user's device or emulator is the user's own manual test)
