# thought-capture Specification

## Purpose

Lets the user record a thought with its situation and belief rating, correct its wording later, and remove it for good.

## Requirements

### Requirement: User can capture a thought
The app SHALL let the user record a thought made of a situation, an anxious thought and a belief rating, a whole number from 0 to 10 set with a slider that starts at 5. The situation and the anxious thought SHALL be required, and the rating given at capture SHALL be kept as the thought's first belief rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-001 | Capture a thought | user fills in situation and anxious thought, sets a rating, then saves | the thought is saved with that rating and shown at the top of the Thoughts list |
| TC-002 | Missing situation | user saves with the situation empty | an error is shown on the situation and nothing is saved |
| TC-003 | Missing anxious thought | user saves with the anxious thought empty | an error is shown on the anxious thought and nothing is saved |
| TC-005 | Spaces only | user enters only spaces in a text field and saves | the field counts as empty and an error is shown |
| TC-006 | Rating limits | user moves the rating slider | it moves in whole numbers only, from 0 to 10 |
| TC-007 | Leave without saving | user leaves the capture form without saving | nothing is saved |
| TC-015 | Default rating | user opens the capture form and saves without touching the slider | the slider showed 5 and the thought is saved with rating 5 |

### Requirement: User can edit a thought
The app SHALL let the user change the situation and the anxious thought of a saved thought, under the same rules as capture. The edit form SHALL NOT change the belief rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-008 | Edit text | user changes the text and saves | the detail shows the new text and the same rating |
| TC-009 | Edit leaves a field empty | user clears a field and saves | an error is shown and the old text is kept |
| TC-010 | No rating control | user opens the edit form | no rating slider is shown |
| TC-011 | Leave without saving | user leaves the edit form without saving | the old text is kept |

### Requirement: User can delete a thought
The app SHALL ask for confirmation before deleting a thought. A confirmed delete SHALL permanently remove the thought and all of its belief ratings.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-012 | Delete confirmed | user taps Delete and confirms | the thought is gone from the Thoughts list |
| TC-013 | Delete cancelled | user taps Delete and cancels | the thought is still there |
| TC-014 | Nothing left behind | a thought is deleted | none of its text or ratings remains stored |
