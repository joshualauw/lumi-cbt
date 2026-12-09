# Proposal

## Why

Today an exercise is either "Done" (a record exists) or not, and most forms refuse to save until a required field is filled. Finishing the book's worksheets is the whole point of Lumi, but the user often has half an answer and wants to save it and come back. Doneness lets an exercise be saved at any stage and shows how far along it is, as "m of n parts filled", while remembering which part each of those is, for later screens.

## What Changes

- Every exercise field becomes optional. Saving never fails for missing content, including a completely empty form. This replaces the required statement (Detective), required choice (Control check), required place (Body feelings) and required plan, prediction and what happened (Predict and test).
- Each exercise defines its named parts once, in one shared list. The intro page and doneness both read it, so they cannot drift apart. Each part has a stable key, a label and a rule for when it counts as filled.
- Doneness is `filled parts / applicable parts`, computed on read from the saved answers. Nothing new is stored and no migration is needed.
- The thought picker shows `[icon] m/n done` under a thought that has a record: a filled check when every part is filled, an outlined check otherwise. A thought with no record shows nothing, and an empty saved record shows `0/n done`. The picker never shows part names.
- The picker lists thoughts that are not fully done first, then fully done ones. A partly done thought stays on top.
- The per-part breakdown (which parts are filled, missing or not applicable) is built and tested now and available through a provider. No screen shows it yet.
- Part rules: Control check's let-go part drops out of the total when "In my control" is chosen. Predict and test's "What happened" and "Whether your prediction was right" count only while "I tested it" is on. Body feelings' "What it feels like" counts when any chosen place has text. Whitespace-only text counts as empty. A malformed record counts as nothing filled.
- Predict and test's intro page now lists four parts, because the new part list drives it.

## Capabilities

### New Capabilities
- `exercise-doneness`: each exercise's named parts, when a part counts as filled or not applicable, and how the count is derived from the saved answers.

### Modified Capabilities
- `detective-exercise`: nothing is required to save; the picker mark after saving or deleting becomes the `m/n done` label.
- `control-check-exercise`: nothing is required to save, so the choice is optional; the picker mark becomes the `m/n done` label.
- `body-feelings-exercise`: nothing is required to save, so a place is optional; the picker mark becomes the `m/n done` label.
- `predict-and-test-exercise`: nothing is required to save, including what happened while "I tested it" is on; the picker mark becomes the `m/n done` label.
- `exercise-thought-picker`: option label `m/n done` with its icon, no label without a record, and ordering by fully done instead of any record.
- `exercise-list`: an intro names the exercise's parts (four for Predict and test) instead of always three.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | exercise-parts | — | Shared parts and doneness types, one parts list per exercise, the catalog and intro page reading it |
| T002 | optional-saving | — | Drop every required rule from the four exercise forms and validators so any form saves |
| T003 | picker-doneness | T001 | Picker reads each thought's doneness: `m/n done` label, icon, order, and the doneness provider |

## Impact

- **Users and features** (GLOSSARY.md): Me; the Exercises feature. Therapist view is unchanged.
- **Out of scope**: showing doneness or part names anywhere except the picker's count; any stored or exported doneness; changing the saved sheet's messages; the Rescore flow.
- **Code**: `lib/features/exercises/` (new `logic/doneness/` folder, because `logic/` already holds 8 files; the catalog; the intro screen; the four form screens and answers validators; the picker screen and `picker_order`; providers), `lib/db/daos/exercise_records_dao.dart` (one query returns answers text per thought instead of ids). Tests mirror these under `test/features/exercises/` and `test/db/`.
- **Data**: none. `exercise_records.answers` is read as it is; no table or migration changes.
- **GLOSSARY.md will change** (at archive, through `/domain-expert`): "Doneness" is a new term, and the starter-exercise table's "(required)" notes for Detective and Predict and test no longer hold, since nothing is required.
- **ARCHITECTURE.md**: no change expected.
- **UI**: yes, so a `mockup.html` is expected. It covers the picker option states and the Predict and test intro.
