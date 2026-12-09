# Tasks

## 1. Shared doneness types

- [x] 1.1 [feat] Create `lib/features/exercises/logic/doneness/doneness.dart` with `PartState`, `PartStatus`, `Doneness` (`parts`, `done`, `total`, `missing`, `isComplete`), `ExercisePart<A>`, `ExerciseParts<A>` and the non-generic `ExercisePartList` (`labels`, `evaluate(String answersJson)`); verify `flutter analyze` is clean
- [x] 1.2 [test] Add `test/features/exercises/logic/doneness/doneness_test.dart` with a fake part list: nothing filled, all filled, a not-applicable part leaving the total, `missing` in order, `isComplete` false when the total is 0; verify the tests pass (covers ED-006, ED-008)

## 2. Parts per exercise

- [x] 2.1 [feat] Create `logic/doneness/detective_parts.dart`: keys `trueClues`, `disproveClues`, `statement`, labels "Clues that make it feel true", "Clues that disprove it", "A realistic thought"; a clue list is filled with one non-blank clue; verify `flutter analyze` is clean
- [x] 2.2 [test] Add `test/features/exercises/logic/doneness/detective_parts_test.dart`: labels and order, one clue enough, empty list missing, statement filled, spaces-only empty, malformed JSON gives 0 of 3, per-part states of a statement-only record; verify the tests pass (covers ED-001, ED-007, ED-009, ED-010, ED-012, ED-013, ED-014, ED-029)
- [x] 2.3 [feat] Create `logic/doneness/control_check_parts.dart`: keys `control`, `reason`, `letGo`, labels from the intro text; let-go applies unless `ControlLevel.inControl` is chosen (no choice means it applies); verify `flutter analyze` is clean
- [x] 2.4 [test] Add `control_check_parts_test.dart`: labels and order, Partly gives 3 parts, In my control gives 2 with let-go not applicable, no choice gives 0 of 3, In my control with Why filled is 2 of 2 and complete; verify the tests pass (covers ED-002, ED-015, ED-016, ED-017, ED-018, ED-030)
- [x] 2.5 [feat] Create `logic/doneness/body_feelings_parts.dart`: keys `places`, `feel`, `strength`; "What it feels like" is filled when any chosen place has non-blank text; verify `flutter analyze` is clean
- [x] 2.6 [test] Add `body_feelings_parts_test.dart`: labels and order, a place with no text is 1 of 3, text on only one of two chosen places counts, a strength counts; verify the tests pass (covers ED-003, ED-019, ED-020, ED-021)
- [x] 2.7 [feat] Create `logic/doneness/predict_and_test_parts.dart`: keys `plan`, `prediction`, `outcome`, `right`; the last two are filled only while `tested` is true; all four always apply; verify `flutter analyze` is clean
- [x] 2.8 [test] Add `predict_and_test_parts_test.dart`: labels and order, plan and prediction with the switch off is 2 of 4, outcome and right count only with the switch on, all four filled is 4 of 4 and complete; verify the tests pass (covers ED-004, ED-022, ED-023, ED-024, ED-025)

## 3. Catalog and intro page

- [x] 3.1 [feat] In `exercise_catalog.dart` change `ExerciseInfo.parts` from `List<String>` to a required `ExercisePartList` and point the four entries at the new part lists, deleting their string lists; verify `flutter analyze` is clean
- [x] 3.2 [feat] In `exercise_intro_screen.dart` render the numbered lines from `exercise.parts.labels`, matching the mockup frame "Predict and test intro" (four numbered parts, the fourth "Whether your prediction was right"); verify the intro test in 3.3 passes
- [x] 3.3 [test] Update `test/features/exercises/screens/exercise_intro_test.dart`: the Detective, Control check and Body feelings intros still number three parts, and the Predict and test intro numbers four, ending with "4. Whether your prediction was right"; verify the tests pass (covers ED-005, EL-004, EL-015, EL-020, EL-025)
- [x] 3.4 [test] Run `flutter analyze` and `flutter test test/features/exercises`; verify both pass with the other intro scenarios (EL-005, EL-006, EL-011, EL-016, EL-021, EL-026) still green (covers EL-005, EL-006, EL-011, EL-016, EL-021, EL-026)
