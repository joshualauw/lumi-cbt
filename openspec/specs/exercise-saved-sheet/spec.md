# exercise-saved-sheet Specification

## Purpose

The sheet shown after the user saves any exercise: it confirms the save and leads the user to the thought or on to the other exercises. It is the same for every exercise except for the message it carries.

## Requirements

### Requirement: A saved sheet appears after an exercise is saved
After a successful save of any exercise, the app SHALL show a bottom sheet that keeps its normal light background, with a small green circle holding a white checkmark at its top center, the title Saved, a message written for that exercise, a prominent Go to thought button and an Explore other exercises text button. Its content SHALL be centered and the sheet SHALL stay until the user dismisses it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ES-001 | After Detective | user saves a valid Detective | the saved sheet is shown |
| ES-002 | After Control check | user saves a valid Control check | the saved sheet is shown |
| ES-003 | Sheet stays | the sheet is shown and the user does nothing | the sheet stays on screen |
| ES-004 | Look | the sheet is shown | its background is the normal light one, not green, with a small green circle holding a white checkmark at the top center and its content centered |
| ES-006 | Message per exercise | the sheet is shown after Detective and after Control check | each shows a message about its own exercise, and Detective's talks about the clues |
| ES-016 | After Body feelings | user saves a valid Body feelings | the saved sheet is shown with a message about how it feels in the body |
| ES-017 | Content | the sheet is shown | it shows the title Saved, a message, a prominent Go to thought button and an Explore other exercises text button |
| ES-018 | After Predict and test | user saves a valid Predict and test | the saved sheet is shown with a message about having planned and predicted |

### Requirement: The checkmark animates once and respects reduced motion
When the sheet appears, its checkmark circle SHALL animate once, in a short, calm motion, and the buttons SHALL be usable while it plays. When the device asks for reduced motion, the checkmark SHALL be shown at once with no motion.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ES-013 | Plays once | the sheet appears | the checkmark circle animates into place once and then stays still |
| ES-014 | Reduced motion | the sheet appears while the device asks for reduced motion | the checkmark is shown complete at once, with no animation |
| ES-024 | Usable while it plays | the sheet has just appeared | Go to thought and Explore other exercises work without waiting for the animation to end |

### Requirement: The sheet leads to the thought or to the other exercises
Go to thought SHALL close the sheet and open the detail page of the thought the exercise was saved for, from which Back opens the Thoughts area. Explore other exercises SHALL close the sheet and open the Exercises list. Dismissing the sheet by any other means SHALL also open the Exercises list. The sheet SHALL NOT offer Rescore; the thought's detail page keeps its own Rescore button.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ES-019 | Go to thought | user taps Go to thought | the sheet closes and that thought's detail page opens |
| ES-020 | Back from that detail | user goes back from the detail opened by Go to thought | the Thoughts area opens |
| ES-021 | Explore other exercises | user taps Explore other exercises | the sheet closes and the Exercises list opens |
| ES-022 | Dismissed | user dismisses the sheet by tapping outside it, swiping it down or going back | the Exercises list opens |
| ES-023 | No rescore on the sheet | the sheet is shown | it has no Rescore button, and the thought's detail page opened from it still has its Rescore button |
