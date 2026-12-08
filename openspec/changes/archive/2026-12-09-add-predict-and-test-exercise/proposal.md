# Proposal

## Why

Predict and test is the last starter exercise on the glossary list: the user plans a small test of an anxious thought, writes what they expect, and records what actually happened. It is added exactly like the other exercises. At the same time the saved sheet that follows every exercise changes its job: rescoring now happens on the thought itself, so the sheet should lead back to the thought or on to the next exercise, which suits doing several exercises in a row.

## What Changes

- **Predict and test exercise**, run on one chosen thought, like the other exercises:
  - Shows the thought's situation and anxious thought, read-only.
  - "What could you do to test this?" (required), with a short hint to pick something small and safe, ideally one the therapist knows about.
  - "What do you think will happen?" (required).
  - A switch labelled "I tested it", off at first. Turning it on shows "What actually happened?" (required while the switch is on) and "Was your prediction right?" (optional): As predicted, Partly or Not as predicted.
  - One Predict and test per thought, edited in place with no history, deleted with its thought, deletable on its own, and marked Done in the picker as soon as it is saved. The picker is unchanged.
- **Saved sheet, for all four exercises**:
  - "Rescore now" and its dialog follow-up leave the sheet. Rescoring stays on the thought detail page and the thought card menu.
  - The sheet now has a prominent **Go to thought** button (opens the thought's detail page, Back lands on Thoughts) and an **Explore other exercises** text button (opens the Exercises list).
  - Dismissing the sheet by any means opens the Exercises list.
  - The look, the one-time checkmark animation and the per-exercise message stay.
- **Exercises area** lists Predict and test last, after Detective; its intro names its three parts.
- Not part of this change: planned-versus-done states, reminders, a date for the test, next and previous exercise buttons, any change to Rescore itself, any change to the picker.

## Capabilities

### New Capabilities

- `predict-and-test-exercise`: running Predict and test on a thought, its required fields, the "I tested it" switch, one record per thought, and deleting it.

### Modified Capabilities

- `exercise-saved-sheet`: the sheet's buttons and where they lead change, and it also follows a Predict and test save.
- `exercise-list`: the Exercises area lists the Predict and test card last, and its intro names its parts.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | saved-sheet-navigation | — | The shared sheet gets Go to thought and Explore other exercises, loses Rescore now, and every exercise and its tests follow |
| T002 | predict-and-test | T001 | Predict and test answers, validation, provider, form with the switch, delete, catalog entry, list and intro |

## Impact

- Code: `lib/features/exercises` (the shared sheet and the three existing form screens' sheet use, new Predict and test answers, form screen and catalog entry, provider). No router change: routes come from the catalog. No database change: answers go into the existing `exercise_records` table under a new key, `predict_and_test`.
- Tests: the saved sheet tests, the Detective journey test and the Control check and Body feelings sheet tests change to the new buttons and destinations; new tests for Predict and test, and for the Exercises area and intro.
- No new library.
- GLOSSARY.md will need an update at archive: the Predict and test row under Starter exercises ("Plan a test, predict the outcome, then record the actual outcome") now names the plan, the prediction, an "I tested it" switch that reveals what happened and whether the prediction was right. The Rescore feature row still holds. The archive step hands this to `/domain-expert`; this change does not edit it.
- ARCHITECTURE.md: no change expected.
- The Purpose line of the `exercise-saved-sheet` main spec still says the sheet "invites a rescore" and sends the user to Thoughts; a delta cannot change an existing Purpose, so T001 updates that one paragraph in the main spec directly (see its design).
- Out of scope: planned-versus-done states, reminders or notifications, a date for the test, next and previous exercise buttons, any change to Rescore or to the picker.
