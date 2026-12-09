# Proposal

## Why

The thought detail's Exercises section only lists exercises that already have a saved record, and hides itself when there is none. A new thought therefore shows nothing, and the user cannot see at a glance which exercises are still waiting. Showing every exercise, attempted or not, turns the section into the thought's checklist.

## What Changes

- The Exercises section lists **every** exercise, in the order the app lists exercises, and is always shown. It is no longer hidden when the thought has no record.
- An exercise **with a saved record** keeps today's card unchanged, even when nothing is filled yet: icon, name, `m/n done` (`0/n done` for an empty record) and one line per applicable part.
- An exercise **with no record** is a card with its icon in a muted style and its name on the header line, and the text "Not yet attempted" on its own line below the name. No part lines and no `m/n done`, because an exercise with no record has no doneness.
- The two states stay distinct: a record saved with nothing filled reads `0/n done` with its part lines; no record reads "Not yet attempted".
- Tapping any card opens that exercise's form for the thought. For a not-yet-attempted exercise the form opens empty. Deleting a record from the form returns to the detail, where the card is back to "Not yet attempted".
- A screen reader reads an unattempted card as "<name>, not yet attempted".
- The provider that feeds the section returns every catalog exercise, with no doneness when there is no record. Nothing new is stored and no migration is needed.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `thought-detail`: the Exercises section lists every exercise instead of only those with a record and is never hidden; a new card state for an exercise with no record; the part lines and doneness requirements are scoped to cards with a record; opening and deleting scenarios are reworded.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | unattempted-exercise-cards | — | Provider returns every exercise with optional doneness; the section always shows; a muted "Not yet attempted" card variant; semantics and tests |

## Impact

- **Users and features** (GLOSSARY.md): Me; the Exercises feature, seen from the thought's page. Therapist view unchanged.
- **Out of scope**: reordering cards by state; any picker or Exercises-area change; counting unattempted exercises anywhere; showing part lines for an unattempted exercise; a "start" button separate from the card tap.
- **Code**: `lib/features/exercises/providers/exercise_providers.dart` (`ThoughtExercise.doneness` becomes nullable, provider lists the whole catalog), `lib/features/exercises/widgets/thought_exercises/thought_exercises_section.dart` (no empty early return) and `thought_exercise_card.dart` (not-yet-attempted variant). Tests mirror these under `test/`.
- **Data**: none. `exercise_records` is read as it is; no table or migration changes.
- **GLOSSARY.md**: no change. "Doneness" already says an exercise with no record has no doneness; "Not yet attempted" is a display label, not a new term.
- **ARCHITECTURE.md**: no change.
- **UI**: yes, so `mockup.html` is expected. It covers a thought with no record, a mix of states, and the card in each state.
