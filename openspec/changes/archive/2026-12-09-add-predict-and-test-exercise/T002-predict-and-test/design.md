---
status: done
depends_on: [T001]
---

# Design

## Context

See proposal.md and the `predict-and-test-exercise` spec. Control check is the closest model: answers as JSON in the existing `exercise_records` table, a form built on `ExerciseFormLoader`, `ChoiceBoxes`, `showExerciseSavedSheet` and `confirmAndDeleteExerciseRecord`, and a catalog entry that the router and the Exercises area read. Control check also has the rule that Predict and test copies: a field that is shown only for some choice, kept while the form is open and dropped on save when hidden.

## Goals / Non-Goals

**Goals:**
- Predict and test as one answers file, one form and one catalog entry, with nothing special in the picker, the sheet or the router.

**Non-Goals:**
- A planned-versus-done state, reminders, a date for the test.
- Any change to the picker or to the shared exercise pieces beyond T001.

## Decisions

- **Key and storage**: `ExerciseKeys.predictAndTest = 'predict_and_test'`. No schema change.
- **Answers**: `PredictAndTestAnswers` holds `plan`, `prediction`, `tested` (a flag), `outcome` and an optional `PredictionRight` (`asPredicted`, `partly`, `notAsPredicted`, stored by name and never renamed). Stored as `{"plan":"","prediction":"","tested":false,"outcome":"","right":null}`. The flag is saved on purpose, not guessed from whether the result is filled. Malformed or unknown data opens as a blank form, like `ControlCheckAnswers`.
- **Validation**: `validatePredictAndTest` trims every text and requires the plan and the prediction, and, only when `tested` is true, the outcome (messages "Write what you could do", "Write what you think will happen", "Write what happened"). With `tested` false it saves an empty outcome and no `right`. It reports one error per field so the form can show each under its own field.
- **Form state**: three text controllers (plan, prediction, outcome), the `tested` flag and the `right` choice. The outcome controller and the choice keep their values while the switch is off, so turning it on again restores them; the save drops them (the same rule as Control check's let-go text).
- **Widgets**: plain multi-line `TextField`s for the three texts, the plan field with a hint line under it; a `SwitchListTile` labelled "I tested it" (at least 48dp tall) for the flag; `ChoiceBoxes<PredictionRight>` for the answer. No new shared widget.
- **Catalog**: `predictAndTestExercise` (slug `predict-and-test`, name "Predict and test", a flask icon, `Icons.science_outlined`, a one-line description, about text and the three parts: the test you plan, what you predict, what happened), placed last after Detective, as in the glossary order. The saved message, shared by every save, is "Now that you have planned and predicted, how strongly do you believe this thought?", kept as a constant in the form screen like the others.
- **Picker unchanged**: a saved record, with or without a result, is Done (PA-022). Nothing in the picker or its order depends on the switch.
- **Deviation from ARCHITECTURE.md**: none. No new library.

## Risks / Trade-offs

- [A required outcome stops the user saving a plan with the switch on] → the switch is the user's own statement that the test is done; to save a plan first, leave it off (PA-008).
- [Text typed in the outcome is lost when the switch is off at save] → it stays in the form until saved, and PA-015 covers it coming back.
- [Three required fields with their own messages make the form long] → each error sits under its own field, and the form scrolls.
