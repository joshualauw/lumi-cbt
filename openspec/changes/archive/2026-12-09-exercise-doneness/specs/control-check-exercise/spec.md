# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: The choice is required, the texts are optional`
- TO: `### Requirement: Nothing is required to save`

## MODIFIED Requirements

### Requirement: Nothing is required to save
Control check SHALL be saved whatever is filled in, including an empty form, so the choice, the Why text and the let-go text are all optional. A text left empty or with only spaces SHALL be saved as empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CC-006 | Texts optional | user saves with a choice and both texts empty | the Control check is saved |
| CC-007 | Spaces only | user saves with only spaces in the Why field | the Why text is saved as empty |
| CC-026 | Empty form saves | user saves with no box chosen and nothing written | the Control check is saved with no choice and no texts |
| CC-027 | Choice optional | user saves with a Why text and no box chosen | the Control check is saved with that text and no choice |

### Requirement: Each thought has one Control check, edited in place
A thought SHALL have at most one Control check. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved values. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Control check.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CC-013 | First save | user saves a Control check for a thought that has none | the thought now has a Control check |
| CC-014 | Reopen | user chooses a thought that has a Control check | the form opens with its saved choice and texts |
| CC-015 | Save again | user changes the form and saves again | the thought still has one Control check, with the new values |
| CC-016 | Leave unsaved | user changes the form and leaves without saving | the saved Control check keeps its earlier values |
| CC-017 | Thought deleted | user deletes a thought that has a Control check | its Control check is deleted too |
| CC-018 | Doneness shown | a thought has a Control check | the Control check picker shows its doneness as m/n done |
