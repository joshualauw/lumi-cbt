# Tasks

## 1. The day panel

- [x] 1.1 [feat] Add `dayEntryProvider` (a stream family over `watchDay`) and `lib/features/diary/widgets/day_panel.dart`: a `Card.outlined` with the long date in `titleSmall`, then for an entry the mood emoji at 28 sp with its name in `titleMedium` and the text in `bodyLarge` in full, or for a day with a mood and no text no text area, or for an empty day "Nothing written for this day." muted, matching mockup frames "T003 - DC-013, DN-004, DN-005, DN-009 ...", "T003 - DN-006 - A long entry ..." and "T003 - DN-007 - An entry with a mood and no text"; use it in `DiaryScreen` in place of the date-only panel; verify with the test in 1.2
- [x] 1.2 [test] Widget-test the panel: 8 December with Good and text shows "Tuesday 8 December 2026", the emoji, "Good" and the text, 9 December reads "Wednesday 9 December 2026", a twenty-line entry is shown in full and the page scrolls, a mood-only entry shows no empty text area, an empty day shows the message, no mood is shown as a number, selecting another day swaps the panel (covers DN-003, DN-004, DN-005, DN-006, DN-007, DC-013)

## 2. Delete

- [x] 2.1 [feat] Add the trash icon (shared `DeleteIconButton`, tooltip "Delete entry") at the panel's top right for an entry, calling `confirmDelete` with the title "Delete this entry?" and the message "The entry for 8 December 2026 will be deleted. This cannot be undone." and then `deleteEntry`, matching mockup frame "T003 - DN-025, DN-026 - Trash icon"; verify with the test in 2.2
- [x] 2.2 [test] Widget-test delete: the trash asks first and deletes nothing, the message names the day and says it cannot be undone, Delete leaves the panel with the empty message and the cell with its number and the placeholder, Cancel, tapping outside and going back keep the entry, nothing of the text is left in the table and the day can be saved again (covers DN-025, DN-026, DN-027, DN-028, DN-029, DC-027)

## 3. Wrap-up

- [x] 3.1 [test] Run `dart format`, `flutter analyze` and the full `flutter test`; verify no warnings and all tests pass (covers none: whole-suite check). The pencil icon and the Add entry button are not part of this ticket; DN-008 and DN-009 are covered in T004
