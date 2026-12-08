---
status: done
depends_on: []
---

# Design

## Context

See proposal.md for why. Thoughts live in `lib/db/tables/thoughts.dart`; `ThoughtsDao` builds every `ThoughtSummary` from one raw SQL (`_summarySql`) and writes through `createThought` and `updateThoughtText`. `ThoughtFormBody` (create and edit modes) is the single form used by the capture screen, the edit screen and the exercise picker's new-thought form, so a control added there reaches all three. Validation is plain Dart in `logic/thought_input.dart`. The schema is at version 4 with `drift_schemas/default/drift_schema_v4.json`.

## Goals / Non-Goals

**Goals:**
- Store, validate, pick and edit a priority per thought.
- Keep saved thoughts working with no priority.

**Non-Goals:**
- Showing priority anywhere (that is T002) or sorting by it.
- A default priority.

## Decisions

- **Column**: add a nullable `priority` text column to `thoughts`, mapped to a Dart enum `ThoughtPriority { low, medium, high }` with Drift's `textEnum`. Alternative: an integer 1 to 3. Text keeps the stored value readable and avoids a magic number; the enum is only ever appended to, never renamed, because Drift stores its name. Nullable because older thoughts have no priority and inventing one would put a flag on a thought the user never rated.
- **Migration v4 to v5**: `from4To5` adds the column with `m.addColumn`, leaving every existing row null. Regenerate the snapshot (`drift_schemas/default/drift_schema_v5.json`), the generated steps and the generated migration tests with the project's `make-migrations` flow, and commit them (ARCHITECTURE.md Storage). No table rebuild is needed because the column is nullable.
- **Summary and DAO**: add `priority` (nullable) to `ThoughtSummary` and `_summarySql` and `_toSummary`. `createThought` and `updateThoughtText` take a required priority. The text edit never touches belief ratings, so TC-045 holds with no change to rating code.
- **Validation**: `ThoughtText` stays the starting values of the form (a thought saved before priority existed has no priority, so it cannot hold a non-null one). A new `ThoughtEdit extends ThoughtText` carries a chosen, non-null `priority` and is what `validateThoughtText` returns; `NewThoughtInput` extends it. Both validators take `ThoughtPriority?` and fail with a new `ThoughtField.priority` error ("Choose a priority") when it is null. This is what makes the edit form ask older thoughts for a choice. The edit constructors take `initialPriority` next to `initial`.
- **Picker widget**: a new `PriorityPicker` in `features/thoughts/widgets/`: three equal boxes in a `Row`, each at least 48dp tall, labeled Low, Medium, High. The chosen box has a primary-color border and primary-color, bolder text; the others have the neutral outline. Colors come from the theme's `ColorScheme`, not from the flag colors. Each box is a selectable semantic item ("Low, selected"). Alternative: Material's `SegmentedButton`, rejected because its look and checkmark do not match the "three boxes with a colored border" ask.
- **Form body**: `ThoughtFormBody` holds `ThoughtPriority? _priority` (initial value from `initial` when editing), renders the sentence and the picker below the "when it happened" field in both modes, and clears the field error on change, like the rating. Edit mode now submits the priority with the text; `EditThoughtScreen` passes it to `updateThoughtText`.
- **No deviation** from ARCHITECTURE.md; no new package.

## Risks / Trade-offs

- [A generated file drifts from the table] → run codegen and `make-migrations`, then the migration test, before finishing.
- [Older thoughts cannot be saved on edit without picking a priority] → intended (spec TC-043); the error is shown on the priority and the rest of the form is kept.
- [Renaming an enum value later breaks stored rows] → treat the three names as permanent; noted in the table's doc comment.
