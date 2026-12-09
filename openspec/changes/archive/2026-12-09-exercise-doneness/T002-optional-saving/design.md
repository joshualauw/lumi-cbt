---
status: done
depends_on: []
---

# Design

## Context

Each exercise has a `validateX` function in `logic/x_answers.dart` that returns an `XValidation` with either cleaned data or an error text, and a form screen that shows that error and stops the save: Detective needs the statement, Control check the choice, Body feelings a place, and Predict and test the plan, the prediction and, while "I tested it" is on, what happened. The answers classes already store empty values and read missing data as empty. See proposal.md - Why.

## Goals / Non-Goals

**Goals:**
- Every form saves whatever is filled in, including an empty form.
- The cleaning that `validateX` did besides refusing (trimming, dropping blank clues, keeping only chosen places, dropping let-go and result text that do not apply) stays exactly as it is.

**Non-Goals:**
- No doneness or part logic (T001), no picker change (T003).
- No change to the saved sheet, delete flows or the "I tested it" switch behavior.

## Decisions

- **Replace `validateX` with a plain cleaning function** (`cleanDetective`, `cleanControlCheck`, `cleanBodyFeelings`, `cleanPredictAndTest`) that returns the cleaned `XAnswers` directly. Delete the `XValidation` classes and the `*Required` message constants. Rationale: nothing can fail any more, so a result type with an optional error would only invite dead branches. Alternative considered: keep `validateX` and have it never return errors; rejected as misleading names.
- **Forms stop holding error state.** Remove the `_*Error` fields, their `setState` calls and the places that show them (the statement's `errorText`, Control check's "Choose one" message, Body feelings' places message, Predict and test's three field errors and the `error:` parameter of its text field). Anything shared that only existed to show those errors and is now unused is removed too, so analysis stays clean.
- **Save always proceeds** to `saveRecord` and the saved sheet, guarded only by the existing `_saving` flag. An empty form creates a record, which the picker shows as `0/n done` (T003).
- **Predict and test keeps its tested rule**: when "I tested it" is off, what happened and the prediction answer are not saved (PA-014); when it is on and they are empty, the record is saved with the switch on and no result (PA-033).
- **Control check and Body feelings keep their conditional rules**: let-go text is dropped when the choice is "In my control" or empty (CC-011), and text of an unchosen place is dropped (BF-014).
- **Existing tests of the removed refusals are deleted, not rewritten**: the scenarios they covered no longer exist (DE-009, CC-005, BF-020, PA-005, PA-006, PA-007, PA-011).
- **No deviation from ARCHITECTURE.md.** GLOSSARY.md's starter-exercise table still says "(required)" for some answers; noted in the proposal Impact.

## Risks / Trade-offs

- [An accidental empty save makes an empty record that then shows `0/n done`] → Intended by the proposal; the user can delete the record from the form, as for any record.
- [Removing error UI leaves dead helpers or imports] → The tasks run `flutter analyze` and fail on unused code.
