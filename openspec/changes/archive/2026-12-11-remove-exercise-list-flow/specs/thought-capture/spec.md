# Spec Delta

## REMOVED Requirements

### Requirement: A thought can also be created from an exercise's picker
**Reason**: The standalone exercise thought picker is removed; thoughts are captured from the Thoughts area.
**Migration**: Capture new thoughts from the Thoughts area, then open exercises from the thought's detail screen.

## MODIFIED Requirements

### Requirement: A thought has a priority
The app SHALL let the user give every new thought a priority of Low, Medium or High, chosen from three boxes side by side labeled Low, Medium and High, under the sentence "How much attention does this thought deserve?". No box SHALL be chosen at first, the priority SHALL be required, and the chosen box SHALL show a green border and highlighted text.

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

### Requirement: A thought's date is when it was saved
Every thought SHALL carry the date and time it was saved, set once when it is saved and never changed afterwards, not by editing and not by a rescore. No form SHALL offer a field for it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-046 | No date field | user opens the capture form and the edit form | neither shows a date or time field |
| TC-047 | Set at save | user saves a thought at 09:15 | the thought's date and time is 09:15 |
| TC-048 | Edit leaves it | user changes a thought's text and priority and saves | its date and time is what it was before |
| TC-049 | Rescore leaves it | user rescores a thought | its date and time is what it was before |
