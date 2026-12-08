# exercise-saved-sheet Specification

## Purpose

The sheet shown after the user saves any exercise: it confirms the save, invites a rescore, and sends the user back to Thoughts. It is the same for every exercise except for the message it carries.

## Requirements

### Requirement: A saved sheet appears after an exercise is saved
After a successful save of any exercise, the app SHALL show a bottom sheet that keeps its normal light background, with a small green circle holding a white checkmark at its top center, the title Saved, a message written for that exercise, a prominent Rescore now button and a Not now text button. Its content SHALL be centered and the sheet SHALL stay until the user dismisses it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ES-001 | After Detective | user saves a valid Detective | the saved sheet is shown |
| ES-002 | After Control check | user saves a valid Control check | the saved sheet is shown |
| ES-003 | Sheet stays | the sheet is shown and the user does nothing | the sheet stays on screen |
| ES-004 | Look | the sheet is shown | its background is the normal light one, not green, with a small green circle holding a white checkmark at the top center and its content centered |
| ES-005 | Content | the sheet is shown | it shows the title Saved, a message, a prominent Rescore now button and a Not now text button |
| ES-006 | Message per exercise | the sheet is shown after Detective and after Control check | each shows a message about its own exercise, and Detective's talks about the clues |
| ES-016 | After Body feelings | user saves a valid Body feelings | the saved sheet is shown with a message about how it feels in the body |

### Requirement: The sheet sends the user back to Thoughts
Not now, and dismissing the sheet by any means, SHALL open the Thoughts area. Rescore now SHALL close the sheet and then open the rescore dialog for the thought; cancelling the dialog SHALL open the Thoughts area, and saving it SHALL open that thought's detail page, from which Back opens the Thoughts area.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ES-007 | Dismissed | user dismisses the sheet by tapping outside it, swiping it down or going back | the Thoughts area opens |
| ES-008 | Not now | user taps Not now | the Thoughts area opens |
| ES-009 | Rescore now | user taps Rescore now | the sheet closes and the rescore dialog opens for the thought, never on top of the sheet |
| ES-010 | Dialog cancelled | user cancels the rescore dialog opened from the sheet | the Thoughts area opens |
| ES-011 | Dialog saved | user saves a changed rating in the dialog opened from the sheet | the thought's detail page opens with the new rating first |
| ES-012 | Back from that detail | user goes back from the detail opened after saving | the Thoughts area opens |

### Requirement: The checkmark animates once and respects reduced motion
When the sheet appears, its checkmark circle SHALL animate once, in a short, calm motion, and the buttons SHALL be usable while it plays. When the device asks for reduced motion, the checkmark SHALL be shown at once with no motion.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ES-013 | Plays once | the sheet appears | the checkmark circle animates into place once and then stays still |
| ES-014 | Reduced motion | the sheet appears while the device asks for reduced motion | the checkmark is shown complete at once, with no animation |
| ES-015 | Usable while it plays | the sheet has just appeared | Rescore now and Not now work without waiting for the animation to end |
