# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Realistic statement is required`
- TO: `### Requirement: Nothing is required to save`

## MODIFIED Requirements

### Requirement: Nothing is required to save
Detective SHALL be saved whatever is filled in, including an empty form. The realistic thought and both clue lists SHALL be optional. Clues left blank SHALL be dropped when saving, and a realistic thought of only spaces SHALL be saved as empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-010 | Clues optional | user saves with a statement and no clues | the Detective is saved |
| DE-011 | Blank clue dropped | user saves with a clue line left blank | the blank clue is not saved |
| DE-029 | Empty form saves | user saves with nothing filled in | the Detective is saved with no clues and no statement |
| DE-030 | Statement optional | user saves with clues and no statement | the Detective is saved with its clues and no statement |
| DE-031 | Spaces only | user saves with only spaces in the statement | the statement is saved as empty |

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
| DE-027 | Doneness gone | a Detective is deleted | the picker shows no doneness label for that thought |
| DE-028 | Start over | user opens the form again for that thought | the form is empty |
