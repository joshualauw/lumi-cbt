# Tasks

Nothing is committed unless the user asks. Widget tests follow `ARCHITECTURE.md`: a real in-memory database through `tester.runAsync`, fixed fake time instead of `pumpAndSettle` while a spinner can show, and unmount then pump before closing the database. Start from `test/helpers/thoughts_test_app.dart`.

## 1. Answers and rules

- [x] 1.1 [feat] Add `lib/features/exercises/logic/exercise_keys.dart` (the `detective` key) and `detective_answers.dart` (`DetectiveAnswers` with JSON in and out, malformed JSON giving empty answers, and `validateDetective` that trims, drops blank clues and requires the statement); verify `flutter analyze` passes
- [x] 1.2 [test] Add `test/features/exercises/logic/detective_answers_test.dart`: valid answers pass, an empty or spaces-only statement fails with its message, no clues is valid, blank clues are dropped and others kept in order, JSON round-trips, and malformed JSON reads as empty; verify tests pass (covers DE-009, DE-010, DE-011)

## 2. Providers

- [x] 2.1 [feat] Add `lib/features/exercises/providers/exercise_providers.dart` with `exerciseRecordsDaoProvider`, `detectiveRecordProvider` (family by thought id) and `detectiveDoneIdsProvider`; verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/features/exercises/providers/exercise_providers_test.dart` with a `ProviderContainer` over an in-memory database: the record provider is null before a save and shows the answers after it, and the done set gains the thought after a save and loses it after the thought is deleted; verify tests pass (covers DE-013, DE-016)

## 3. Thought picker

- [x] 3.1 [feat] Add `DetectivePickScreen` in `lib/features/exercises/screens/` with a Material 3 dropdown of every thought (situation above the anxious thought, shortened, a "Detective done" mark) that opens the form route on selection, and add `/exercises/detective/pick` to `lib/app/router.dart`; verify `flutter analyze` passes and the screen opens by path
- [x] 3.2 [test] Add `test/features/exercises/screens/detective_pick_test.dart`: two thoughts at different times list the later one first, each option shows the situation and a shortened anxious thought, a thought with a Detective is marked and one without is not, and choosing an option opens that thought's form; verify tests pass (covers DE-001, DE-002, DE-003, DE-004)

## 4. Detective form

- [x] 4.1 [feat] Add `ClueListField` in `lib/features/exercises/widgets/` (text rows with add and remove, 48dp buttons, labelled) and verify with `flutter analyze` and a widget test of adding and removing a row
- [x] 4.2 [feat] Add `DetectiveFormScreen` in `lib/features/exercises/screens/` showing the thought read-only above the two clue lists and the statement field, filled once from the saved record, showing the statement message when validation fails, and saving through `saveRecord`; add `/exercises/detective/thought/:thoughtId` to the router and leave to `/exercises` when the thought is missing; verify `flutter analyze` passes
- [x] 4.3 [test] Add `test/features/exercises/screens/detective_form_test.dart`: the form shows the thought and all three parts, the thought text cannot be edited, a clue can be added to and removed from each list, saving with an empty statement writes nothing and shows the message, saving with only a statement works, a blank clue is not stored, a first save creates the record, reopening shows the saved values, saving again changes the same record, and leaving after typing changes nothing stored; verify tests pass (covers DE-005, DE-006, DE-007, DE-008, DE-009, DE-010, DE-011, DE-012, DE-013, DE-014, DE-015)

## 5. Bottom sheet

- [x] 5.1 [feat] After a successful save show a bottom sheet (dismissible by tap outside, swipe and Back, never closing itself) with a "Go to Thoughts" button, and go to `/thoughts` whenever the sheet closes; verify `flutter analyze` passes
- [x] 5.2 [test] Add `test/features/exercises/screens/detective_sheet_test.dart`: the sheet appears after a valid save, is still there after a long fake wait, the button lands on Thoughts, and tapping outside it, swiping it down and Back each land on Thoughts; verify tests pass (covers DE-017, DE-018, DE-019, DE-020)
