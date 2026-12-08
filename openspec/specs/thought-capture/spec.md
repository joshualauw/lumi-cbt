# thought-capture Specification

## Purpose

Lets the user record a thought with its situation and belief rating, correct its wording later, and remove it for good.

## Requirements

### Requirement: User can capture a thought
The app SHALL let the user record a thought made of a situation, an anxious thought and a belief rating, a whole number from 0 to 10 set with a slider that starts with no rating chosen. The situation, the anxious thought and the rating SHALL be required, and the rating given at capture SHALL be kept as the thought's first belief rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-001 | Capture a thought | user fills in situation and anxious thought, sets a rating, then saves | the thought is saved with that rating and shown at the top of the Thoughts list |
| TC-002 | Missing situation | user saves with the situation empty | an error is shown on the situation and nothing is saved |
| TC-003 | Missing anxious thought | user saves with the anxious thought empty | an error is shown on the anxious thought and nothing is saved |
| TC-005 | Spaces only | user enters only spaces in a text field and saves | the field counts as empty and an error is shown |
| TC-006 | Rating limits | user moves the rating slider | it moves in whole numbers only, from 0 to 10 |
| TC-007 | Leave without saving | user leaves the capture form without saving | nothing is saved |
| TC-016 | Rating not chosen | user fills in situation and anxious thought and saves without choosing a rating | an error is shown on the rating and nothing is saved |
| TC-017 | Rating starts unset | user opens the capture form | no rating is chosen yet |

### Requirement: User can edit a thought
The app SHALL let the user change the situation, the anxious thought, when it happened and the priority of a saved thought, from the Edit item of its card's menu, under the same rules as capture. The edit form SHALL NOT show or change the belief rating. Priority SHALL be changed in place and keep no history. Its Save button SHALL be as wide as the screen's content, and saving SHALL return to the Thoughts list.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-008 | Edit text | user changes the text and saves | the Thoughts list shows the new text and the same rating |
| TC-009 | Edit leaves a field empty | user clears a field and saves | an error is shown and the old text is kept |
| TC-010 | No rating control | user opens the edit form | no rating slider is shown |
| TC-011 | Leave without saving | user leaves the edit form without saving | the old text is kept |
| TC-018 | Save returns to the list | user saves valid changes | the Thoughts list is shown again |
| TC-019 | Full-width Save | user opens the edit form | the Save button spans the full width of the content |
| TC-041 | Edit shows priority | user opens the edit form of a thought with priority Low | the three boxes are shown with Low chosen |
| TC-042 | Edit changes priority | user chooses High on the edit form and saves | the Thoughts list shows the thought with priority High, and the same text and rating |
| TC-043 | Older thought needs a choice | user opens the edit form of a thought saved before priority existed and saves without choosing | no box is chosen at first, an error is shown on the priority and nothing is changed |
| TC-044 | No priority history | user changes a thought's priority twice | only the latest priority is kept |
| TC-045 | Rating history untouched | user changes a thought's priority | its belief rating history is the same as before |

### Requirement: User can delete a thought
The app SHALL ask for confirmation before deleting a thought, whether the delete is started from the Delete item of its card's menu or from the trash icon at the top right of the edit form. A confirmed delete SHALL permanently remove the thought and all of its belief ratings.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-012 | Delete confirmed | user chooses Delete from the card menu and confirms | the thought is gone from the Thoughts list |
| TC-013 | Delete cancelled | user chooses Delete from the card menu and cancels | the thought is still there |
| TC-014 | Nothing left behind | a thought is deleted | none of its text or ratings remains stored |
| TC-020 | Trash on the edit form | user opens the edit form | a trash icon is shown at the top right of its app bar |
| TC-021 | Delete from the edit form | user taps the trash icon and confirms | the thought is deleted and the Thoughts list is shown without it |
| TC-022 | Cancel from the edit form | user taps the trash icon and cancels | the thought is kept and the edit form stays as it was, including what was typed |

### Requirement: A thought can also be created from an exercise's picker
The app SHALL let the user create a thought from an exercise's thought picker, under exactly the rules of capture: the situation, the anxious thought and the rating are required, the rating is a whole number from 0 to 10, the rating given is kept as the thought's first belief rating, and the thought records when it happened.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-023 | Created in a picker | user saves a valid new thought in an exercise's picker | the thought is saved with that rating as its first belief rating and is in the Thoughts list |
| TC-024 | Same required fields | user saves in a picker with the situation or anxious thought empty, or no rating chosen | an error is shown on that field and nothing is saved |
| TC-031 | When it happened in a picker | user opens the new-thought form in an exercise's picker | the date and time field is there, starting at the current moment |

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

### Requirement: A thought has a priority
The app SHALL let the user give every new thought a priority of Low, Medium or High, chosen from three boxes side by side labeled Low, Medium and High, under the sentence "How much attention does this thought deserve?". No box SHALL be chosen at first, the priority SHALL be required, and the chosen box SHALL show a green border and highlighted text. The exercise picker's new-thought form SHALL follow the same rules.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-033 | Three levels | user opens the capture form | three boxes labeled Low, Medium and High are shown side by side |
| TC-034 | Question above | user opens the capture form | the sentence "How much attention does this thought deserve?" is shown above the boxes |
| TC-035 | Starts unset | user opens the capture form | no box is chosen |
| TC-036 | Choose one | user taps Medium | only Medium is chosen, with a green border and highlighted text |
| TC-037 | Change the choice | user taps High after Medium | only High is chosen |
| TC-038 | Missing priority | user fills in the rest and saves without choosing a priority | an error is shown on the priority and nothing is saved |
| TC-039 | Saved with priority | user chooses High and saves a valid thought | the thought is saved with priority High |
| TC-040 | In an exercise picker | user opens the new-thought form in an exercise's picker | the same three boxes are shown, none chosen, and saving without one shows the error |
