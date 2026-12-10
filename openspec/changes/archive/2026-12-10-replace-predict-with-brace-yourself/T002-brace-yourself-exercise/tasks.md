# Tasks

## 1. Answers and parts

- [x] 1.1 [feat] Replace `ExerciseKeys.predictAndTest` with `braceYourself = 'brace_yourself'` and add `logic/brace_yourself_answers.dart` (`BraceYourselfAnswers` with `action`, `worst`, `best`, `likely`, tolerant `fromJson`, `toJson`, `cleanBraceYourself` that trims); verify analyze is clean
- [x] 1.2 [test] Answers tests: round trip, missing and malformed JSON read as empty, texts are trimmed and spaces-only becomes empty; verify the tests pass (covers BY-007, BY-008)
- [x] 1.3 [feat] Add `logic/doneness/brace_yourself_parts.dart` with the four always-applying parts and labels What you will do, The worst that could happen, The best that could happen, What is most likely; verify analyze is clean
- [x] 1.4 [test] Parts tests: the labels and their order, two filled answers is 2 of 4, all four is complete, spaces only counts as missing; verify the tests pass (covers ED-004, ED-032, ED-033, ED-034)

## 2. The form, saving and deleting

- [x] 2.1 [feat] Replace `predictAndTestRecordProvider` with `braceYourselfRecordProvider` and add `screens/brace_yourself_form_screen.dart` to the mockup's form frames: read-only thought, four titled multi-line fields with the hint under the first, Save, and Delete in the app bar only for a saved record; verify the form opens at `/exercises/brace-yourself/thought/<id>`
- [x] 2.2 [feat] Save with nothing required through `saveRecord`, show the saved sheet with the message "Now that you have braced yourself, how strongly do you believe this thought?", and wire Delete through `confirmAndDeleteExerciseRecord` with the title and text from the mockup; verify by saving and deleting in a widget test
- [x] 2.3 [test] Form widget tests: parts and read-only thought, hint, no switch or choice boxes, empty form saves, one part alone saves, reopen shows saved answers, save again keeps one record, leaving unsaved keeps the old answers, and the saved sheet message; verify the tests pass (covers BY-001, BY-002, BY-003, BY-004, BY-005, BY-006, BY-009, BY-010, BY-011, BY-012, ES-018)
- [x] 2.4 [test] Delete and data tests: Delete offered only with a record, asks first, confirm deletes and closes, cancel keeps it, the thought, ratings, exposures and other records stay, the form is empty afterwards, and deleting a thought deletes its record; verify the tests pass (covers BY-013, BY-015, BY-016, BY-017, BY-018, BY-019, BY-020, BY-021)

## 3. Catalog, list, intro and picker

- [x] 3.1 [feat] Replace the Predict and test entry in `exercise_catalog.dart` with Brace yourself (key, slug `brace-yourself`, name, `Icons.shield_outlined`, one-line description, about text from the mockup, its parts and form), in the fourth place; verify the Exercises list, intro and picker show it
- [x] 3.2 [test] Update the exercises list, intro and picker tests: the fourth card is Brace yourself with a shield icon and no Predict and test card, the intro names the four parts ending with What is most likely, Start opens the picker, and the picker shows a thought's doneness as m/n done; verify the tests pass (covers EL-022, EL-023, EL-024, EL-025, EL-026, EL-027, ED-005, BY-014)

## 4. Remove Predict and test

- [x] 4.1 [refactor] Delete `predict_and_test_answers.dart`, `doneness/predict_and_test_parts.dart`, `predict_and_test_form_screen.dart` and their four test files, and rename the Predict and test mentions in `exercise_providers_test`, `exercises_screen_test`, `exercise_intro_test` and `thought_exercises_section_test`; verify `grep -ri predict lib test` shows only the retired key list and its tests
- [x] 4.2 [test] Run the whole suite and `flutter analyze`; verify both pass with no Predict and test left
