# Spec Delta

## MODIFIED Requirements

### Requirement: User can edit a thought
The app SHALL let the user change the situation, the anxious thought and the priority of a saved thought, from the Edit item of its card's menu, under the same rules as capture. The edit form SHALL NOT show or change the belief rating. Priority SHALL be changed in place and keep no history. Its Save button SHALL be as wide as the screen's content, and saving SHALL return to the Thoughts list.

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

### Requirement: A thought can also be created from an exercise's picker
The app SHALL let the user create a thought from an exercise's thought picker, under exactly the rules of capture: the situation, the anxious thought and the rating are required, the rating is a whole number from 0 to 10, and the rating given is kept as the thought's first belief rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-023 | Created in a picker | user saves a valid new thought in an exercise's picker | the thought is saved with that rating as its first belief rating and is in the Thoughts list |
| TC-024 | Same required fields | user saves in a picker with the situation or anxious thought empty, or no rating chosen | an error is shown on that field and nothing is saved |

## ADDED Requirements

### Requirement: A thought's date is when it was saved
Every thought SHALL carry the date and time it was saved, set once when it is saved and never changed afterwards, not by editing and not by a rescore. No form SHALL offer a field for it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-046 | No date field | user opens the capture form, the edit form and the new-thought form in an exercise's picker | none of them shows a date or time field |
| TC-047 | Set at save | user saves a thought at 09:15 | the thought's date and time is 09:15 |
| TC-048 | Edit leaves it | user changes a thought's text and priority and saves | its date and time is what it was before |
| TC-049 | Rescore leaves it | user rescores a thought | its date and time is what it was before |

## REMOVED Requirements

### Requirement: A thought records when it happened
**Reason**: The user relies on the saved time alone, so a second, editable date is no longer kept.
**Migration**: See "A thought's date is when it was saved". TC-025 to TC-032 are retired and not reused.
