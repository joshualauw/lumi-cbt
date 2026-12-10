# Proposal

## Why

Predict and test asked the user to plan a test, predict, then record the result. Exposures now records what really happened, day by day, with a score and a note, so the "tested it / what happened / was I right" half of Predict and test duplicates it. What Exposures lacks is the expectation to compare against: what the user would do if forced into the situation again, and the worst, best and most likely outcomes. One expectation per thought, set before facing it, is what many exposures can then be read against.

## What Changes

- **Remove Predict and test** entirely: its form, intro, catalog entry, key, specs and all saved Predict and test records. The user has no records worth keeping, so a migration deletes them. **BREAKING**: the exercise and its data are gone.
- **Add Brace yourself**, a new exercise in the same position (fourth) with its own key. One record per thought, edited in place, nothing required to save, saved at any stage, deletable. Four parts, each a multi-line text answer:
  1. What you will do: "What will you do if you are forced into this situation again?"
  2. The worst that could happen: "What is the worst thing that could happen?"
  3. The best that could happen: "What is the best thing that could happen?"
  4. What is most likely: "What is most likely to happen?"
- **Doneness** keeps its model (m/n parts with text). All four parts always apply, so the "I tested it" rule goes away.
- **Backup:** an old backup that holds Predict and test records still imports; those records are left out.

### Decisions for the user to confirm

- **"What usually triggers this situation?" is dropped.** The thought's Situation already holds the kind of situation, so the question would repeat it. Easy to add back as a part.
- **"What is most likely to happen?" is added** as the realistic middle between worst and best, so exposures can be compared with it too.
- **Part order** follows the question order above: what you will do first, then worst, best, most likely.

## Capabilities

### New Capabilities

- `brace-yourself-exercise`: the Brace yourself form, its saving and editing in place, and deleting.

### Modified Capabilities

- `exercise-list`: the fourth card, its icon and its intro page are Brace yourself's, not Predict and test's.
- `exercise-doneness`: Brace yourself's four parts replace Predict and test's, and the "result only while I tested it" rule is retired.
- `exercise-saved-sheet`: the message after saving Brace yourself replaces the one for Predict and test.
- `data-backup`: records of an exercise Lumi no longer has are left out on import.

### Retired Capabilities

- `predict-and-test-exercise`: every requirement is removed and the main spec is deleted at archive.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | retire-predict-and-test-data | — | Schema 10 migration that deletes the saved Predict and test records, one shared list of retired exercise keys, and an import that leaves retired exercise records out of a backup |
| T002 | brace-yourself-exercise | T001 | Replace Predict and test with Brace yourself in the app: its answers, parts, form with delete, catalog entry (list, intro, picker), saved message and doneness, with the old code and tests removed |

## Impact

- **Users and features** (GLOSSARY.md): Me; the Exercises feature (its starter exercise list). Exposures, Diary and Rescore are untouched.
- **Out of scope**: any change to Exposures, a "did the worst happen?" tick on an exposure, charts or tallies comparing exposures to the expectation, linking Brace yourself to the Coping kit, a Brace yourself that is not tied to a thought, a Brace yourself card or its answers on the thought detail (it shows there like any other exercise, in the Exercises section), and migrating old Predict and test text into the new parts.
- **Code**: `lib/features/exercises/` (remove the Predict and test answers, parts and form; add the Brace yourself ones; the catalog entry and key), `lib/db/app_database.dart` (schema 10, a data-only migration), `lib/features/settings/logic/backup_codec.dart` (skip retired exercise records). Tests mirror these under `test/`, and `drift_schemas/` gets a version 10 snapshot.
- **Data**: no table changes. The migration from version 9 deletes the rows of `exercise_records` whose exercise is `predict_and_test`. The backup format stays at version 1.
- **GLOSSARY.md**: will change at archive, through `/domain-expert`. Proposed: in the starter exercises table the Predict and test row becomes **Brace yourself** (what will I do if forced into this again, the worst, the best and the most likely thing that could happen); the Features row and the "borrowed book exercises" wording loosened, since Brace yourself is the user's own design, not the book's; Exercise and Doneness terms need no change. "Starter exercises (all four built…)" stays true.
- **ARCHITECTURE.md**: no change. The migration is a routine schema step.
- **UI**: yes, so `mockup.html` is expected. It covers the Exercises list and the Brace yourself intro, the thought picker, the form (empty, half filled, filled, with Delete on a saved one) and the saved sheet.
