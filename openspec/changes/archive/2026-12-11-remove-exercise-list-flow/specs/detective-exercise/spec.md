# Spec Delta

## MODIFIED Requirements

### Requirement: Each thought has one Detective, edited in place
A thought SHALL have at most one Detective. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved values. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Detective.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-012 | First save | user saves a Detective for a thought that has none | the thought now has a Detective |
| DE-013 | Reopen | user opens the form for a thought that has a Detective | the form opens with its saved clues and statement |
| DE-014 | Save again | user changes the form and saves again | the thought still has one Detective, with the new values |
| DE-015 | Leave unsaved | user changes the form and leaves without saving | the saved Detective keeps its earlier values |
| DE-016 | Thought deleted | user deletes a thought that has a Detective | its Detective is deleted too |

### Requirement: User can delete a thought's Detective
The Detective form SHALL offer Delete only for a thought that already has a Detective. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Detective, never the thought, its belief ratings or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-021 | Delete offered | user opens the form for a thought that has a Detective | a Delete action is shown |
| DE-022 | Not offered when none | user opens the form for a thought with no Detective | no Delete action is shown |
| DE-023 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| DE-024 | Confirmed | user confirms | the Detective is deleted and the form closes |
| DE-025 | Cancelled | user cancels the confirmation | the Detective is kept and the form stays as it was |
| DE-026 | Rest untouched | a Detective is deleted | the thought and its belief ratings are still there |
| DE-028 | Start over | user opens the form again for that thought | the form is empty |
