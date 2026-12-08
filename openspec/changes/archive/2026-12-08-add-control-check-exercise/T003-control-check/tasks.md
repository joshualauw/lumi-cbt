# Tasks

## 1. Make the exercise flow reusable

- [x] 1.1 [refactor] Give `ExerciseInfo` a `slug`, derived `introRoute`, `pickRoute` and `formPath`, `formRoute(id)` and a `formBuilder`, and register every exercise's intro, picker and form routes from `exerciseCatalog` in `router.dart`; verify the existing exercise tests pass with unchanged paths
- [x] 1.2 [refactor] Add `ExerciseFormLoader` and `confirmAndDeleteExerciseRecord`, and move `DetectiveFormScreen` onto them; verify the Detective form, delete and sheet tests pass unchanged (covers DE-005, DE-012, DE-013, DE-021, DE-022, DE-023, DE-024, DE-025, DE-028)

## 2. Control check answers

- [x] 2.1 [feat] Add `ExerciseKeys.controlCheck`, `ControlLevel`, `ControlCheckAnswers` (JSON in and out, malformed gives a blank form) and `validateControlCheck` (choice required, texts trimmed, let-go dropped for In my control); verify with unit tests
- [x] 2.2 [test] Cover the answers and validation: JSON round trip, malformed JSON, missing choice, spaces only, let-go dropped for In my control and kept for Partly and Outside (covers CC-005, CC-006, CC-007, CC-011, CC-012)
- [x] 2.3 [feat] Add `controlCheckRecordProvider`; verify it reads and updates through the existing records DAO in a provider test (covers CC-013, CC-014)

## 3. Control check form

- [x] 3.1 [feat] Build `ControlCheckFormScreen` on the loader: read-only thought, the question and `ChoiceBoxes<ControlLevel>`, the optional Why field, the let-go field shown only for Partly and Outside my control, Save with the choice required, the saved sheet with its message, and Delete only for a saved record; verify by running the form for a thought
- [x] 3.2 [test] Form tests: parts and read-only thought, choosing and changing the box, choice required, texts optional and spaces dropped, let-go shown and hidden and not saved when hidden (covers CC-001, CC-002, CC-003, CC-004, CC-005, CC-006, CC-007, CC-008, CC-009, CC-010, CC-011, CC-012)
- [x] 3.3 [test] Record tests: first save, reopen shows saved values, save again updates one record, leaving unsaved keeps the old values, deleting the thought deletes it, Done mark in the picker (covers CC-013, CC-014, CC-015, CC-016, CC-017, CC-018)
- [x] 3.4 [test] Delete tests: offered only when saved, asks first, confirm closes the form, cancel keeps everything, thought and Detective untouched, form empty afterwards (covers CC-019, CC-020, CC-021, CC-022, CC-023, CC-024, CC-025)
- [x] 3.5 [test] Saved sheet after a Control check save (covers ES-002, ES-006)

## 4. Catalog, list and intro

- [x] 4.1 [feat] Add `controlCheckExercise` (sliders icon, one-line description, about text, three parts, form builder) first in `exerciseCatalog`; verify the Exercises area lists it above Detective and its intro and Start work
- [x] 4.2 [test] Exercises area and intro tests: Control check card with icon, order above Detective, tapping opens its intro, the intro names its three parts, Start opens its picker, Start with no thoughts (covers EL-012, EL-013, EL-014, EL-015, EL-016)
