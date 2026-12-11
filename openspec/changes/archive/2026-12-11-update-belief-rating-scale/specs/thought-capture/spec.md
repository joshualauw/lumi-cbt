# Spec Delta

## MODIFIED Requirements

### Requirement: User can capture a thought
The app SHALL let the user record a thought made of a situation, an anxious thought and a belief rating, a whole number from 1 to 10 set with a slider that starts with no rating chosen and displays the chosen score with its band name (Comfortable for 1 to 4, Manageable for 5 to 7, Unapproachable for 8 to 10) in the band color. The situation, the anxious thought and the rating SHALL be required, and the rating given at capture SHALL be kept as the thought's first belief rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-001 | Capture a thought | user fills in situation and anxious thought, sets a rating, then saves | the thought is saved with that rating and shown at the top of the Thoughts list |
| TC-002 | Missing situation | user saves with the situation empty | an error is shown on the situation and nothing is saved |
| TC-003 | Missing anxious thought | user saves with the anxious thought empty | an error is shown on the anxious thought and nothing is saved |
| TC-005 | Spaces only | user enters only spaces in a text field and saves | the field counts as empty and an error is shown |
| TC-006 | Rating limits | user moves the rating slider | it moves in whole numbers only, from 1 to 10, showing the chosen score and its band label |
| TC-007 | Leave without saving | user leaves the capture form without saving | nothing is saved |
| TC-016 | Rating not chosen | user fills in situation and anxious thought and saves without choosing a rating | an error is shown on the rating and nothing is saved |
| TC-017 | Rating starts unset | user opens the capture form | no rating is chosen yet |
