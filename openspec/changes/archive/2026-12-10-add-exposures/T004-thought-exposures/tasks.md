# Tasks

## 1. Showing a day

- [x] 1.1 [feat] Add `DiaryViewController.showDay(DateTime)` (sets the shown month and the selected day, ignored for a day after today) and the helper `showDiaryDay(context, ref, date)` in `lib/features/diary/providers/` that calls it and then `context.go('/diary')`; verify with the test in 2.3

## 2. The section

- [x] 2.1 [feat] Add `exposuresForThoughtProvider` (a stream family over `watchForThought`) and `lib/features/exposures/widgets/thought_exposures_section.dart`: a title "Exposures" with the count, one outlined card of rows at least 56 high separated by dividers (the date as `formatDayLong`, the score pill, the note in full when there is one, a chevron) inside a list capped at about 300 high that scrolls inside itself with a visible scrollbar, "You have not faced this thought yet. Add an exposure from the Diary." when empty, each row one button reading "date, 6 out of 10, note, opens in Diary", with no edit or delete and no belief rating, matching mockup frames "T004 - EH-001 to EH-005, EH-013, EH-014 - Thought detail: Exposures" and "T004 - EH-006 - Thought detail with no exposures yet"; verify with the test in 2.3
- [x] 2.2 [feat] Place the section in `ThoughtDetailScreen` after `BeliefRatingCard` and before `ThoughtExercisesSection`, and make a row call `showDiaryDay` for its day; verify with the test in 2.3
- [x] 2.3 [test] Widget-test the section and the jump: the section sits between the belief rating card and the Exercises, its title shows the count, a row shows "Tuesday 8 December 2026", "6/10" and the note, rows run 8 December, 1 December, 24 November, a row without a note has no empty note area, a thought with none shows the message, another thought's exposures are not listed, an exposure added in the Diary appears when the thought is opened, rows have no Edit or Delete, the belief rating card shows no score and the section shows no belief rating, each row is one button at least 48 high with its spoken label, tapping the 8 December row opens the Diary on December 2026 with 8 selected and the Exposures card showing that exposure, tapping the 24 November row opens November 2026 with 24 selected, and Diary is marked selected in the bar (covers EH-001, EH-002, EH-003, EH-004, EH-005, EH-006, EH-007, EH-008, EH-009, EH-010, EH-011, EH-012, EH-013, EH-014, EH-015, EH-016)
- [x] 2.4 [test] Widget-test the capped list: with eight exposures the list is no taller than 300 and the Exercises section starts at the same place as with three, with one exposure the list is only as tall as its row, dragging the list reveals the older rows without moving the page and tapping one opens its day in the Diary, and a scrollbar is shown with the next row cut off when there are more rows than fit (covers EH-017, EH-018, EH-019, EH-020)

## 3. Wrap-up

- [x] 3.1 [test] Run `dart format`, `flutter analyze` and the full `flutter test`; verify no warnings and all tests pass (covers none: whole-suite check)
