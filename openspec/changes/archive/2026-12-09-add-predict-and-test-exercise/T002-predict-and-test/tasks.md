# Tasks

## 1. Answers

- [x] 1.1 [feat] Add `ExerciseKeys.predictAndTest`, `PredictionRight`, `PredictAndTestAnswers` (JSON in and out, malformed gives a blank form) and `validatePredictAndTest` (plan and prediction required, outcome required only when tested, texts trimmed, a hidden outcome and answer dropped); verify with unit tests
- [x] 1.2 [test] Cover the answers and validation: JSON round trip, malformed and unknown data, each missing required text fails with its own message, spaces only counts as empty, plan and prediction alone pass, tested without an outcome fails, tested with an outcome passes with or without an answer, tested off drops the outcome and the answer (covers PA-005, PA-006, PA-007, PA-008, PA-011, PA-012, PA-013, PA-014)
- [x] 1.3 [feat] Add `predictAndTestRecordProvider`; verify it reads and follows saves through the existing records DAO in a provider test (covers PA-016, PA-017)

## 2. The form

- [x] 2.1 [feat] Build `PredictAndTestFormScreen` on the loader: read-only thought, the test plan field with its hint, the prediction field, the I tested it switch, the outcome field and the three boxes shown only while the switch is on (values kept while off, dropped on save), Save with the required rules and a message under each field, the saved sheet with its message, and Delete only for a saved record; verify by running the form for a thought
- [x] 2.2 [test] Form tests: parts, read-only thought, the hint, the switch off at first with no result fields, both required fields and their messages, spaces only, plan and prediction alone save and are trimmed (covers PA-001, PA-002, PA-003, PA-004, PA-005, PA-006, PA-007, PA-008)
- [x] 2.3 [test] Switch tests: turning it on shows the field and the boxes with none chosen, turning it off hides them, the outcome is required while on, the prediction answer is optional, a chosen answer is saved, a result typed then switched off is not saved, and comes back when switched on again before saving (covers PA-009, PA-010, PA-011, PA-012, PA-013, PA-014, PA-015)
- [x] 2.4 [test] Record tests: first save, reopen shows plan, prediction, the switch and the result as saved, adding the result later updates the same record, save again, leaving unsaved keeps the old values, deleting the thought deletes it, Done mark with and without a result (covers PA-016, PA-017, PA-018, PA-019, PA-020, PA-021, PA-022)
- [x] 2.5 [test] Delete tests: offered only when saved, asks first, confirm closes the form, cancel keeps everything, thought, ratings and other exercises untouched, form empty afterwards (covers PA-023, PA-024, PA-025, PA-026, PA-027, PA-028, PA-029)
- [x] 2.6 [test] Saved sheet after a Predict and test save shows its own message (covers ES-018)

## 3. Catalog, list and intro

- [x] 3.1 [feat] Add `predictAndTestExercise` last in `exerciseCatalog`; verify the Exercises area lists it after Detective and its intro and Start work
- [x] 3.2 [test] Exercises area and intro tests: Predict and test card with its flask icon, the order Control check, Body feelings, Detective, Predict and test, tapping opens its intro, the intro names its three parts, Start opens its picker; update the earlier order test that lists three cards (covers EL-022, EL-023, EL-024, EL-025, EL-026)
