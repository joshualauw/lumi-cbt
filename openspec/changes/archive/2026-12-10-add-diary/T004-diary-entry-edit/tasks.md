# Tasks

## 1. Mood picker

- [x] 1.1 [feat] Add `lib/features/diary/widgets/mood_picker.dart`: six 48 by 48 buttons spaced across the width, emoji at 28 sp, the chosen one on a `secondaryContainer` circle, each one `Semantics` "Good" with `selected`, and the chosen mood's name in text under the row, matching mockup frame "T004 - DN-001 to DN-003, DN-030, DN-031 - The six moods" and the picker in "T004 - DN-011 ... Edit entry"; verify with the test in 1.3
- [x] 1.2 [feat] Add `validateMood(Mood?)` in `lib/features/diary/logic/` returning "Pick a mood" or null; verify with the test in 1.3
- [x] 1.3 [test] Test the picker and validator: six emoji from saddest to happiest with their names, no number shown, only one mood chosen at a time and its name shown under the picker, each button at least 48 by 48, a button reads its name and whether it is chosen, `validateMood(null)` returns "Pick a mood" (covers DN-001, DN-002, DN-003, DN-017, DN-030, DN-031, DN-032)

## 2. The edit screen

- [x] 2.1 [feat] Add `lib/features/diary/screens/diary_entry_screen.dart` and the route `/diary/:day/edit` (redirecting to `/diary` for a day that does not parse or is after today): title "Add entry" or "Edit entry", the long date, a "Mood" label and the picker, an outlined multi-line text field labelled "What happened" (at least five lines, growing, no limit), and a full-width Save, matching mockup frames "T004 - DN-010 ... Add entry for 5 December", "T004 - DN-014 - Save without a mood", "T004 - DN-020 - Long text" and "T004 - DN-011 ... Edit entry"; verify with the tests in 2.3 and 2.4
- [x] 2.2 [feat] Make Save validate the mood (error "Pick a mood" under the picker and nothing saved), trim the text (spaces only saves as empty), call `saveEntry` for the screen's day and pop back to Diary with that day still selected; fill the form from the saved entry once, never overwriting typing; leaving by back saves nothing; verify with the tests in 2.3 and 2.4
- [x] 2.3 [test] Widget-test adding: Add entry opens a blank form for that day, a Good mood with text saves and Diary shows the entry and the 😊 on that day, mood only saves with no text, saving without a mood shows "Pick a mood" and saves nothing, spaces only saves as empty, adding on a selected 5 December saves for 5 December and not today, leaving without saving saves nothing, Save spans the full content width, the text field shows the label "What happened", long text grows and stays editable (covers DN-010, DN-012, DN-013, DN-014, DN-015, DN-016, DN-018, DN-019, DN-020, DN-033)
- [x] 2.4 [test] Widget-test editing: the pencil opens "Edit entry" with the saved mood chosen and the saved text, changing the mood and saving shows the new mood in the panel and on the cell, saving the same day twice leaves one entry, leaving without saving keeps the old entry (covers DN-011, DN-018, DN-021, DC-025, DC-026)

## 3. Wire the panel

- [x] 3.1 [feat] Add the pencil beside the trash for an entry and the Add entry tonal button (48 high, a plus icon, full width of the card) under the empty message, both pushing `/diary/<day>/edit`, matching mockup frames "T003, T004 - DC-013, DN-008 - Select 5 December" and "T003 - DC-013, DN-004 ... pencil and trash"; verify with the test in 3.2
- [x] 3.2 [test] Widget-test the panel's actions: an empty day shows Add entry and no pencil or trash, a day with an entry shows the pencil and the trash at the top right and no Add entry (covers DN-008, DN-009)

## 4. Wrap-up

- [x] 4.1 [test] Run `dart format`, `flutter analyze` and the full `flutter test`; verify no warnings and all tests pass (covers none: whole-suite check)
