# Tasks

## 1. The Exposures card

- [x] 1.1 [feat] Add `exposuresForDayProvider` (a stream family over `watchDay` for the selected day) and `lib/features/exposures/widgets/score_pill.dart` (the "9/10" pill: `secondaryContainer` fill, `onSecondaryContainer` bold text, 28 high); verify with the test in 1.3
- [x] 1.2 [feat] Add `lib/features/exposures/widgets/exposures_card.dart` and place it under `DayPanel` in `DiaryScreen`: a `Card.outlined` with the title "Exposures" and the day's count, rows separated by `outlineVariant` dividers (situation muted over the anxious thought, the note in full when there is one, the score pill, a 48 by 48 menu), "No exposures this day." when empty, and a full-width tonal Add exposure button 48 high, each row one `Semantics` node reading "situation. thought. 9 out of 10. note", matching mockup frames "T003 - EX-002, EX-003, EX-008 - 8 December", "T003 - EX-004, EX-006 - An exposure with no note" and "T003 - EX-001, EX-005 - Diary, 5 December"; verify with the test in 1.3
- [x] 1.3 [test] Widget-test the card with seeded exposures: it sits below the day panel, a row shows the situation, anxious thought, "9/10" and the note, two exposures show in the order added, a row without a note has no empty note area, a day without exposures shows "No exposures this day." and Add exposure, a day with exposures and no diary entry still says "Nothing written for this day." in the panel, a ten line note is shown in full, selecting another day swaps the rows, editing a thought's text updates its rows, rows are read as situation, thought, "9 out of 10" and note, and Add exposure and each menu are at least 48 by 48 (covers EX-001, EX-002, EX-003, EX-004, EX-005, EX-006, EX-007, EX-008, EX-037, EX-040, EX-041, EX-042)

## 2. Adding

- [x] 2.1 [feat] Wire Add exposure: open the sheet for the selected day, then the dialog for the chosen thought, or for the existing exposure when a logged thought is chosen; the card refreshes from its stream; verify with the test in 2.2
- [x] 2.2 [test] Widget-test adding through the Diary: Add exposure then a thought then a score 9 and a note saves and shows the row, a score only saves with no note, choosing the thought already logged that day opens its exposure and saving 5 leaves one row with 5/10, two different thoughts on one day show two rows, the same thought on two days gives one row on each, a past day saves against that day, and Cancel at the sheet or the dialog adds nothing (covers EX-011, EX-014, EX-019, EX-020, EX-022, EX-024, EX-025, EX-026)

## 3. Edit and delete

- [x] 3.1 [feat] Add the row menu (`PopupMenuButton` tooltip "Exposure actions", Edit with `editIcon` and Delete with `deleteIcon` using `MenuLabel`): Edit opens the dialog with the saved score and note; Delete calls `confirmDelete` with the title "Delete this exposure?" and the message "The exposure for 8 December 2026 will be deleted. This cannot be undone." and then `deleteExposure`, matching mockup frames "T003 - EX-028 - A row's menu" and "T003 - EX-031, EX-032 - Delete"; verify with the test in 3.2
- [x] 3.2 [test] Widget-test the menu: it offers Edit and Delete and is named Exposure actions, Edit opens the saved score and note and saving a changed note updates the row with the same score, Delete asks first and deletes nothing yet, the message names the day and says it cannot be undone, Delete removes the row and leaves other rows, with none left the card says "No exposures this day.", Cancel, tapping outside and going back keep it, nothing of the note stays stored and the thought can be faced again that day (covers EX-028, EX-029, EX-030, EX-031, EX-032, EX-033, EX-034, EX-035, EX-045)
- [x] 3.3 [test] Widget-test that exposures follow their thought: deleting a thought removes its exposures from every day, and rescoring a thought leaves its exposures unchanged (covers EX-036, EX-038)

## 4. Wrap-up

- [x] 4.1 [test] Run `dart format`, `flutter analyze` and the full `flutter test`; verify no warnings and all tests pass (covers none: whole-suite check)
