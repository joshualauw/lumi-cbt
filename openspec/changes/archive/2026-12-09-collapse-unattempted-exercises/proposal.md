# Proposal

## Why

The previous change put a card for every exercise in the thought detail's Exercises section, with the unattempted ones as muted cards. That makes the section long and mixes two different things: work already done and work not started. Moving the not-started exercises into their own collapsed section at the bottom keeps the Exercises section about progress and the page lean.

## What Changes

- The **Exercises** section goes back to listing only exercises with a saved record, as cards unchanged from today (icon, name, `m/n done`, part lines). A record saved with nothing filled still reads `0/n done`. When no exercise has a record, the Exercises title and cards are not shown.
- A new section at the very bottom of the thought detail, titled **Not yet attempted (n)** with n the number of exercises without a record. It is collapsed by default and opens and closes when its header is tapped. It is not shown when every exercise has a record.
- Opened, it lists those exercises in the order the app lists exercises, each as a lean row: a muted icon and the exercise name only. No count, no part lines, no "Not yet attempted" text on the row.
- Tapping a row opens that exercise's form for the thought, empty. Saving it moves the exercise into the Exercises section; deleting a record from a form moves it back into Not yet attempted.
- The section starts collapsed each time the thought is opened; it does not remember being open.
- The header is read aloud with its state, for example "Not yet attempted, 2 exercises, collapsed", and each row as "Detective, not yet attempted".
- **Removed**: the muted "Not yet attempted" card inside the Exercises section, with its line under the name.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `thought-detail`: the Exercises section lists only exercises with a record again and hides when there are none; the card requirements drop the no-record variant; the "reads Not yet attempted" requirement is removed; a new collapsible Not yet attempted section with lean rows, announcements and tapping is added.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | not-yet-attempted-section | — | Split the section's list by record, add the collapsible bottom section and its lean rows, remove the unattempted card variant, update tests |

## Impact

- **Users and features** (GLOSSARY.md): Me; the Exercises feature, seen from the thought's page. Therapist view unchanged.
- **Out of scope**: remembering the expanded state; counts or progress anywhere else; reordering; any change to the Exercises area, the picker, the forms or the data layer.
- **Code**: `lib/features/exercises/widgets/thought_exercises/` gets two new widgets (the collapsible section and its row) next to `thought_exercises_section.dart`, which splits the list; `thought_exercise_card.dart` loses its no-record variant. The provider keeps returning every exercise with nullable doneness, so `exercise_providers.dart` is unchanged. Tests mirror these under `test/`.
- **Data**: none. No table or migration changes.
- **GLOSSARY.md**: no change. "Not yet attempted" is a display label; Doneness already says an exercise with no record has no doneness.
- **ARCHITECTURE.md**: no change.
- **UI**: yes, so `mockup.html` is expected. It covers the detail with the collapsed section, the opened section, a thought with no record, a thought with every exercise attempted, and tapping a row.
