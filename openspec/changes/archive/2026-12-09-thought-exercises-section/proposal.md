# Proposal

## Why

Today the only way back into an exercise already done on a thought is to go to the Exercises area, pick the exercise and pick the thought again. Doneness now says how far along each exercise is and which parts are missing, but no screen shows it. The thought's own page is the natural place to see the exercises done on it and to jump back into one.

## What Changes

- The thought detail screen gets an **Exercises** section below the belief rating card. It lists the exercises that have a saved record for that thought, in the order the app lists exercises. An exercise with no record does not appear, and with none at all the whole section is hidden.
- Each exercise is a card: its icon, name and `m/n done` on the header line, and under it one line per applicable part with a check icon and the part label. A filled part shows a filled check in the primary green; a missing part shows an outlined check in a soft green. Parts that do not apply are not shown.
- State is never carried by colour alone: the icon shape differs and each line is read aloud as "<label>, filled" or "<label>, missing".
- Tapping a card opens that exercise's form for the thought, with the thought and its saved answers prefilled. Back, and Delete from the form, return to the thought detail.
- The section's title is "Exercises", not "Exercises History", because an exercise keeps no history of past runs and "history" already means the belief rating history.
- A data query that watches all of a thought's records and a provider that turns them into per-exercise doneness. Nothing new is stored and no migration is needed.

## Capabilities

### New Capabilities

None.

### Modified Capabilities
- `thought-detail`: the detail page gains the Exercises section, its cards, its part lines, its hidden state and its navigation into the exercise forms.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | thought-exercises-data | — | A DAO query for all of a thought's records and a provider giving each exercise's doneness for the thought, in catalog order |
| T002 | thought-exercises-section | T001 | The Exercises section on the thought detail: cards, part lines, hidden state, navigation to the form |

## Impact

- **Users and features** (GLOSSARY.md): Me; the Exercises feature, seen from the thought's page. Therapist view unchanged.
- **Out of scope**: changing the saved sheet's navigation (dismissing it still opens Exercises); starting an exercise that has no record from the detail; showing doneness anywhere else; any stored or exported doneness; the picker's `m/n done` label.
- **Code**: `lib/db/daos/exercise_records_dao.dart` (one new watch query), `lib/features/exercises/providers/exercise_providers.dart` (one new provider), a new `lib/features/exercises/widgets/thought_exercises/` folder (the widgets folder is already at 7 files, so the new section and card are nested), and `lib/features/thoughts/screens/thought_detail_screen.dart` (shows the section). Tests mirror these under `test/`.
- **Data**: none. `exercise_records` is read as it is; no table or migration changes.
- **GLOSSARY.md**: no change expected. "Doneness" already exists; the title "Exercises" deliberately avoids "history" (see Exercise: "no history of past runs").
- **ARCHITECTURE.md**: no change expected.
- **UI**: yes, so a `mockup.html` is expected. It covers the thought detail with the section (one partly done card, one complete card) and the hidden state.
