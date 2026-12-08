---
status: done
depends_on: []
---

# Design

## Context

See proposal.md and the `exercise-saved-sheet` delta. `showExerciseSavedSheet` in `lib/features/exercises/widgets/saved_sheet.dart` shows the sheet, and after it closes it either opens the rescore dialog (Rescore now) or goes to Thoughts, and pushes the thought's detail page after a saved rescore. Detective, Control check and Body feelings each call it with their own message. Rescoring also exists on the thought detail page (TD-013, TD-014) and the card menu (TL-025), and those do not change.

## Goals / Non-Goals

**Goals:**
- The sheet leads to the thought or to the Exercises list, and a dismissal leads to the Exercises list.
- Every exercise gets this through the one shared function, with no per-exercise navigation code.

**Non-Goals:**
- Any change to Rescore, the rescore dialog, the thought detail or the card menu.
- A change to the look, the checkmark animation or the per-exercise messages.

## Decisions

- **Result of the sheet**: `SavedSheet` pops `true` for Go to thought and nothing else for Explore other exercises (it pops `false`); a dismissal returns `null`. `showExerciseSavedSheet` goes to the thought only for `true`, and to `/exercises` for everything else, so the second button and every dismissal share one path.
- **Go to thought**: go to `/thoughts` first, wait one frame, then push `/thoughts/<id>`, as the old rescore flow did, so Back from the detail lands on Thoughts (ES-020). Explore other exercises and dismissals use `router.go('/exercises')`.
- **Buttons**: "Go to thought" is the prominent `FilledButton` and "Explore other exercises" the `TextButton`, both full width and at least 48dp tall, as the old two were.
- **Rescore code leaves the exercise flow**: the `showRescoreDialog` import and the follow-up logic are removed from `saved_sheet.dart`. The dialog itself stays where it is, used by the thought detail and the card menu.
- **Messages**: the three existing messages end by asking how strongly the user believes the thought. They stay, because Go to thought sits right below them and leads to where Rescore is. No message changes in this ticket.
- **Purpose line**: a delta cannot change an existing capability's Purpose, and the main spec's Purpose says the sheet "invites a rescore" and sends the user back to Thoughts. A task edits that one paragraph in `openspec/specs/exercise-saved-sheet/spec.md` directly, as the OpenSpec instructions describe; the archive sync leaves an existing Purpose untouched, so the edit survives it.
- **Tests move with the behavior**: the sheet tests and the Detective journey test, and the sheet tests inside the Control check and Body feelings form tests, change to the new buttons and destinations, and cite the new ES codes.
- **Deviation from ARCHITECTURE.md**: none.

## Risks / Trade-offs

- [A dismissal now opens Exercises, which can surprise someone who expected to stay put] → it is the specified behavior (ES-022) and the same as Explore other exercises, so one rule covers both.
- [The detail page is pushed before the list is in place] → go to Thoughts, wait a frame, then push, exactly as before, and a test checks Back.
- [Old test comments cite retired codes] → the test tasks replace them with the new codes.
