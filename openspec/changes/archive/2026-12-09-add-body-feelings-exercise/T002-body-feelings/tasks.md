# Tasks

## 1. Answers

- [x] 1.1 [refactor] Rework `body_feelings_answers.dart`: remove `BodyFeeling`, `PlaceFeelings`, `placeSentence`, the `nothingNoticed` flag and the note; add `PlaceText` and `BodyFeelingsAnswers` as places with text plus an optional strength (JSON in and out, malformed or old data opens as a blank form), keep the lead phrase on `BodyPlace`, and make `validateBodyFeelings` require a chosen place ("Choose where you feel it"), trim each text and keep chosen places in fixed order; verify `flutter analyze` is clean
- [x] 1.2 [test] Rework the answers and provider tests: JSON round trip with order and text, malformed and unknown data, old records with feelings or a note open with those parts ignored, no place fails with its message, a place alone passes with empty text, texts trimmed and spaces-only saved as empty, unchosen places dropped, places in fixed order, the seven lead phrases, and the provider follows saves (covers BF-010, BF-013, BF-014, BF-020, BF-021, BF-023, BF-024, BF-036, BF-038)

## 2. The form

- [x] 2.1 [refactor] Rebuild `BodyFeelingsFormScreen`: remove Nothing I can notice, the note, the feelings pills and `PlaceFeelingsRow` (delete its file); show the wrapped places, a labelled multi-line text field per chosen place in fixed order (text kept while the place is unchosen and the form is open, dropped on save), the optional strength, Save with the place required, the saved sheet with its message, and Delete only for a saved record; verify by running the form for a thought
- [x] 2.2 [test] Places tests: form parts, read-only thought, choosing and unchoosing several places, a field appears and goes with its place, fields follow the places row order (covers BF-001, BF-002, BF-003, BF-004, BF-007, BF-012)
- [x] 2.3 [test] Text tests: typed text is saved with its place and trimmed, each place keeps its own text, spaces-only saved as empty, grammar of the labels for Hands and All over, the field's spoken label, a place with no text saves, text of an unchosen place is not saved but comes back if the place is chosen again before saving (covers BF-007, BF-010, BF-013, BF-014, BF-036, BF-037, BF-038, BF-039)
- [x] 2.4 [test] Strength and required tests: boxes with none chosen, strength optional and saved when chosen, saving with no place shows the message and saves nothing, a place alone saves (covers BF-016, BF-017, BF-020, BF-021)
- [x] 2.5 [test] Record tests: first save, reopen shows places, texts and strength, save again updates one record, leaving unsaved keeps the old values, deleting the thought deletes it, Done mark in the picker (covers BF-023, BF-024, BF-025, BF-026, BF-027, BF-028)
- [x] 2.6 [test] Update the delete tests to the new answers (covers BF-029, BF-030, BF-031, BF-032, BF-033, BF-034, BF-035)
- [x] 2.7 [test] Saved sheet after a Body feelings save shows its own message; it must still pass after the rework (covers ES-016)

## 3. Catalog, list and intro

- [x] 3.1 [feat] Add `bodyFeelingsExercise` between Control check and Detective in `exerciseCatalog`; verify the Exercises area lists it in that order and its intro and Start work
- [x] 3.2 [test] Exercises area and intro tests: Body feelings card with its icon, the order Control check, Body feelings, Detective, tapping opens its intro, the intro names its three parts, Start opens its picker (covers EL-017, EL-018, EL-019, EL-020, EL-021)
