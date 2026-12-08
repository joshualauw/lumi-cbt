# Proposal

## Why

Control check is the next starter exercise on the glossary list: it helps the user see which part of an anxious thought is theirs to act on and which is not. Adding it also shows that the exercise flow (intro, picker, form, saved sheet) should be reusable, and the plain saved sheet that follows every exercise needs to feel like a calm reward instead of a bare prompt.

## What Changes

- **Control check exercise**, run on one chosen thought, like Detective:
  - Shows the thought's situation and anxious thought, read-only.
  - A required choice, "Is this in your control?", from three boxes side by side: In my control, Partly, Outside my control.
  - An optional "Why?" text.
  - An optional "What could help me let go of the part I can't control?" text, shown only for Partly and Outside my control and dropped when the choice is In my control.
  - One Control check per thought, edited in place with no history, deleted with its thought, and deletable on its own like Detective.
- **Saved sheet** becomes one shared piece used by both exercises: it keeps its plain white look, with a small green circle holding a white checkmark at the top center that animates once (skipped when the system asks for reduced motion), centered content, and a message written for each exercise. Its buttons and where they lead stay exactly as they are.
- **Exercises area** lists a Control check card, first, then Detective (the glossary order); its intro page names its parts.
- **Reuse**: the three-box look of the priority picker becomes one shared choice widget that both Priority and Control check use; the exercise catalog carries what the router needs, so a new exercise is one catalog entry.
- Next and previous exercise buttons are not part of this change.

## Capabilities

### New Capabilities

- `control-check-exercise`: running Control check on a thought, its rules, one record per thought, and deleting it.
- `exercise-saved-sheet`: the sheet shown after any exercise is saved, its look, its animation and where its buttons lead. It takes over the rules that Detective carried alone.

### Modified Capabilities

- `detective-exercise`: the saved-sheet requirement is removed here and now lives in `exercise-saved-sheet`.
- `exercise-list`: the Exercises area lists the Control check card, and its intro page names its parts.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | saved-sheet | — | Extract the saved sheet from Detective into a shared, restyled and animated widget with a per-exercise message; move its rules to `exercise-saved-sheet` |
| T002 | choice-boxes | — | One shared three-box choice widget; the priority picker uses it with no change in behavior |
| T003 | control-check | T001, T002 | Control check logic, form, record, catalog and routes (generalized), cards and intro, deleting it |

## Impact

- Code: `lib/features/exercises` (new Control check answers, form screen, shared saved sheet, catalog and providers), `lib/app/router.dart` (routes come from the catalog), `lib/shared` (choice-boxes widget), `lib/features/thoughts/widgets/priority_picker.dart` (uses it). No database change: answers go into the existing `exercise_records` table under a new key, `control_check`.
- Tests: Detective's sheet tests move to the shared sheet's codes; new tests for the sheet, the choice widget, Control check answers, form, delete and list.
- No new library: the animation uses Flutter's built-in animation.
- GLOSSARY.md will need an update at archive: the Control check row under Starter exercises now has a choice, a reason and an optional let-go field. The archive step hands this to `/domain-expert`; this change does not edit it.
- ARCHITECTURE.md: no change expected. The shared widget follows the existing rule for widgets used by two or more features, and no library is added.
- Out of scope: next and previous exercise buttons, the other starter exercises, any change to Rescore or to Priority.
