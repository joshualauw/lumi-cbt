# Spec Delta

## MODIFIED Requirements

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
| ES-018 | After Brace yourself | user saves a Brace yourself | the saved sheet is shown with a message about having braced yourself |
