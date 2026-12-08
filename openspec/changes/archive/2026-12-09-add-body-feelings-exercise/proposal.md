# Proposal

## Why

Body feelings is the next starter exercise on the glossary list: it helps the user notice where in the body an anxious thought shows up and what it feels like there, which is often easier to name than the thought itself. The exercise flow (catalog entry, loader, saved sheet, choice boxes) is now reusable, so it can be added without new plumbing.

## What Changes

- **Body feelings exercise**, run on one chosen thought, like Detective and Control check:
  - Shows the thought's situation and anxious thought, read-only.
  - "Where do you feel it?": wrapped pill chips, several can be chosen: Head, Throat, Chest, Stomach, Hands, Legs, All over.
  - For each chosen place, one free text field in the user's own words, labelled with the place ("Head feels", "Hands feel", "All over, it feels"). The text is optional.
  - An optional overall strength: Mild, Medium or Strong.
  - At least one place is required. One Body feelings per thought, edited in place with no history, deleted with its thought, and deletable on its own.
- **Pill chip group**: one shared multi-select pill widget, used for the places.
- **Exercises area** lists a Body feelings card between Control check and Detective (the glossary order); its intro names its three parts.
- **Saved sheet** shows after a Body feelings save, with its own message.
- Not part of this change: preset feeling words, a note field, a "Nothing I can notice" option, a drawn or tappable body map, next and previous exercise buttons, other exercises.

## Capabilities

### New Capabilities

- `body-feelings-exercise`: running Body feelings on a thought, its places and the text for each, its rules, one record per thought, and deleting it.

### Modified Capabilities

- `exercise-list`: the Exercises area lists the Body feelings card in its place, and its intro names its parts.
- `exercise-saved-sheet`: the sheet also follows a Body feelings save, with its own message.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | pill-chips | — | One shared multi-select pill group, wrapped, with the shared selected look and 48dp tap targets |
| T002 | body-feelings | T001 | Body feelings answers, validation, provider, form with a text field per chosen place, delete, catalog entry, list and intro |

## Impact

- Code: `lib/features/exercises` (new answers, form screen and pill widget, catalog entry, provider). No router change: routes come from the catalog. No database change: answers go into the existing `exercise_records` table under a new key, `body_feelings`, as an ordered list of places with their text, plus the strength.
- Tests: the pill widget, the answers, the form, delete, the list and intro, and the saved sheet.
- No new library.
- GLOSSARY.md will need an update at archive: the Body feelings row under Starter exercises ("Describe what the thought feels like in the body") now names the places, a free text for each, and an optional strength. The archive step hands this to `/domain-expert`; this change does not edit it.
- ARCHITECTURE.md: no change expected. The pill widget is a custom exercise widget, which the UI section already allows.
- Out of scope: preset feeling words, a note, a "Nothing I can notice" option, a drawn or tappable body map (a later swap of the places row, with the same saved places), next and previous exercise buttons, other exercises.
