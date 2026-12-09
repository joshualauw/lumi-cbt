# Tasks

## 1. Detective

- [x] 1.1 [feat] In `detective_answers.dart` replace `validateDetective` and `DetectiveValidation` with `cleanDetective` that returns the cleaned `DetectiveAnswers` (trimmed, blank clues dropped, no refusal), and delete `detectiveStatementRequired`; verify `flutter analyze` is clean
- [x] 1.2 [feat] In `detective_form_screen.dart` remove `_statementError` and the statement `errorText` so Save always saves, matching the mockup frame "Empty Detective form"; verify the tests in 1.3 pass
- [x] 1.3 [test] Update `detective_answers_test.dart` and `detective_form_test.dart`: delete the statement-required tests, and cover clues optional, blank clue dropped, an empty form saves, clues without a statement save, a spaces-only statement saves as empty; verify the tests pass (covers DE-010, DE-011, DE-029, DE-030, DE-031)

## 2. Control check

- [x] 2.1 [feat] In `control_check_answers.dart` replace `validateControlCheck` and `ControlCheckValidation` with `cleanControlCheck` that returns `ControlCheckAnswers` (trimmed texts, let-go dropped when In my control is chosen), and delete `controlCheckChoiceRequired`; verify `flutter analyze` is clean
- [x] 2.2 [feat] In `control_check_form_screen.dart` remove `_choiceError` and the "Choose one" message so Save always saves; verify the tests in 2.3 pass
- [x] 2.3 [test] Update `control_check_answers_test.dart` and `control_check_form_test.dart`: delete the choice-required tests, and cover texts optional, spaces-only Why saved as empty, an empty form saves, a Why text without a choice saves; verify the tests pass (covers CC-006, CC-007, CC-026, CC-027)

## 3. Body feelings

- [x] 3.1 [feat] In `body_feelings_answers.dart` replace `validateBodyFeelings` and `BodyFeelingsValidation` with `cleanBodyFeelings` that returns `BodyFeelingsAnswers` (chosen places only, in row order, trimmed texts), and delete `bodyFeelingsPlaceRequired`; verify `flutter analyze` is clean
- [x] 3.2 [feat] In `body_feelings_form_screen.dart` remove `_placesError` and its message so Save always saves; verify the tests in 3.3 pass
- [x] 3.3 [test] Update `body_feelings_answers_test.dart` and `body_feelings_form_test.dart`: delete the place-required tests, and cover a place alone saves, an empty form saves, a strength without a place saves; verify the tests pass (covers BF-021, BF-040, BF-041)

## 4. Predict and test

- [x] 4.1 [feat] In `predict_and_test_answers.dart` replace `validatePredictAndTest` and `PredictAndTestValidation` with `cleanPredictAndTest` that returns `PredictAndTestAnswers` (trimmed texts, outcome and right dropped while the switch is off), and delete the three `predict*Required` constants; verify `flutter analyze` is clean
- [x] 4.2 [feat] In `predict_and_test_form_screen.dart` remove `_planError`, `_predictionError`, `_outcomeError` and the `error:` parameters so Save always saves, including with the switch on and What actually happened empty; verify the tests in 4.3 pass
- [x] 4.3 [test] Update `predict_and_test_answers_test.dart` and `predict_and_test_form_test.dart`: delete the plan, prediction and result-required tests, and cover plan and prediction saved trimmed, an empty form saves, one part alone saves, spaces-only saved as empty, the prediction answer optional, a saved answer kept, and the switch on with no result saving; verify the tests pass (covers PA-008, PA-012, PA-013, PA-030, PA-031, PA-032, PA-033)

## 5. Clean-up

- [x] 5.1 [refactor] Remove any helper, parameter or import left unused by the error-UI removal (for example in `lib/shared/` or `lib/features/exercises/widgets/`); verify `flutter analyze` reports no issues
- [x] 5.2 [test] Run `flutter test test/features/exercises` and confirm the unchanged behavior still holds: let-go not saved for In my control, unchosen place text dropped, result not saved with the switch off (covers CC-011, BF-014, PA-014)
