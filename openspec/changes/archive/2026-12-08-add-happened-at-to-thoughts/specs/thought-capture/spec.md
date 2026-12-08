# Spec Delta

## MODIFIED Requirements

### Requirement: User can edit a thought
The app SHALL let the user change the situation, the anxious thought and when it happened of a saved thought, from the Edit item of its card's menu, under the same rules as capture. The edit form SHALL NOT show or change the belief rating. Its Save button SHALL be as wide as the screen's content, and saving SHALL return to the Thoughts list.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-008 | Edit text | user changes the text and saves | the Thoughts list shows the new text and the same rating |
| TC-009 | Edit leaves a field empty | user clears a field and saves | an error is shown and the old text is kept |
| TC-010 | No rating control | user opens the edit form | no rating slider is shown |
| TC-011 | Leave without saving | user leaves the edit form without saving | the old text is kept |
| TC-018 | Save returns to the list | user saves valid changes | the Thoughts list is shown again |
| TC-019 | Full-width Save | user opens the edit form | the Save button spans the full width of the content |

### Requirement: A thought can also be created from an exercise's picker
The app SHALL let the user create a thought from an exercise's thought picker, under exactly the rules of capture: the situation, the anxious thought and the rating are required, the rating is a whole number from 0 to 10, the rating given is kept as the thought's first belief rating, and the thought records when it happened.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-023 | Created in a picker | user saves a valid new thought in an exercise's picker | the thought is saved with that rating as its first belief rating and is in the Thoughts list |
| TC-024 | Same required fields | user saves in a picker with the situation or anxious thought empty, or no rating chosen | an error is shown on that field and nothing is saved |
| TC-031 | When it happened in a picker | user opens the new-thought form in an exercise's picker | the date and time field is there, starting at the current moment |

## ADDED Requirements

### Requirement: A thought records when it happened
Every thought SHALL have a date and a time for when it happened, separate from when it was saved. On capture it SHALL start at the current moment, and the user SHALL be able to change it with a date picker followed by a time picker. It SHALL NOT be a moment later than now. The edit form SHALL show it and let the user change it under the same rule.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-025 | Starts now | user opens the capture form | the field shows the current date and time |
| TC-026 | Choose when it happened | user picks an earlier date and time and saves | the thought is saved with that date and time |
| TC-027 | Not in the future | user picks a moment later than now and saves | an error is shown on the field and nothing is saved |
| TC-028 | Edit shows it | user opens the edit form | the field shows the date and time the thought has |
| TC-029 | Edit changes it | user changes the date and time on the edit form and saves | the Thoughts list shows the new date and time, with the same text and rating |
| TC-030 | Rating history untouched | a thought is saved or edited with a different date and time | its belief rating history is the same as it would be without the change |
| TC-032 | Picker keeps the old value | user cancels the date picker or the time picker | the field keeps the date and time it had |
