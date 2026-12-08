---
status: done
depends_on: [T001]
---

# Design

## Context

See proposal.md and the `body-feelings-exercise` spec. Control check is the model: answers as JSON in the existing `exercise_records` table, a form built on `ExerciseFormLoader`, `ChoiceBoxes`, `showExerciseSavedSheet` and `confirmAndDeleteExerciseRecord`, and a catalog entry that the router and the Exercises area read. T001 provides `PillChips` for the places. A first version also had preset feeling pills, a "Nothing I can notice" option and a note; after trying it the user chose free text for what it feels like, and dropped the other two. That code exists but is uncommitted and is reworked by this design's tasks.

## Goals / Non-Goals

**Goals:**
- Body feelings as one answers file, one form and one catalog entry, with the least code.
- A saved shape that a later body map can fill in without a change to the stored data.

**Non-Goals:**
- A drawn or tappable body map, preset feelings, a note, a Nothing I can notice option.
- Any change to the router, the database or the other exercises.

## Decisions

- **Key and storage**: `ExerciseKeys.bodyFeelings = 'body_feelings'`. No schema change.
- **Answers**: `BodyFeelingsAnswers` holds an ordered list of `PlaceText` (a `BodyPlace` and its `text`) and an optional `BodyStrength`. Stored as `{"places":[{"place":"head","text":"Tight and numb"}],"strength":"mild"}`. `BodyPlace` (head, throat, chest, stomach, hands, legs, allOver) and `BodyStrength` (mild, medium, strong) are stored by name and never renamed or reordered. Malformed or unknown data opens as a blank form, like `ControlCheckAnswers`. The `BodyFeeling` enum, `PlaceFeelings`, the `nothingNoticed` flag and the note are removed. Records saved by the first version (with feelings lists, a flag or a note) open with those parts ignored, which is acceptable because nothing is released.
- **Validation**: `validateBodyFeelings` requires at least one place ("Choose where you feel it"), trims each text, and keeps only chosen places, in the places row's fixed order. A text of only spaces is saved as empty.
- **Lead phrases**: each `BodyPlace` carries its sentence start ("Head feels", "Hands feel", "All over, it feels"). It is the label of that place's text field and so its spoken label. The sentence function that joined feelings is removed.
- **Form state**: chosen places (a set), one text controller per place created when first needed, and the strength. Text typed for a place that is then unchosen is kept while the form is open, so choosing it again brings it back, and it is dropped on save (same rule as Control check's let-go text). Controllers are disposed with the form.
- **Widgets**: the places row is `PillChips<BodyPlace>` (wrapped), strength is `ChoiceBoxes<BodyStrength>`, and each chosen place's field is a plain multi-line `TextField` labelled with the lead phrase, built inline in the form. `PlaceFeelingsRow` is deleted: a labelled text field needs no widget of its own. Fields show in the places row's fixed order, not tap order, so the form does not jump around.
- **Catalog**: `bodyFeelingsExercise` (slug `body-feelings`, name "Body feelings", `Icons.accessibility_new`, a one-line description, about text and the three parts: where you feel it, what it feels like, how strong it is), placed between Control check and Detective. The saved message is "Now that you have noticed how it feels in your body, how strongly do you believe this thought?" and lives in the form screen as a constant, like the others.
- **Deviation from ARCHITECTURE.md**: none. No new library.

## Risks / Trade-offs

- [A long form on a small screen when many places are chosen] → each place adds one short field, and the form scrolls.
- [Free text is slower to fill in than pills] → chosen by the user after trying both; the text is optional.
- [A map added later wants different data] → the saved shape is already a list of places with their text, which a map can produce.
- [Records saved by the first version lose their feelings] → development data only; nothing is released.
