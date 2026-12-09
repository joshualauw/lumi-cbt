# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: A place is required`
- TO: `### Requirement: Nothing is required to save`

## MODIFIED Requirements

### Requirement: Nothing is required to save
Body feelings SHALL be saved whatever is filled in, including an empty form. No place, no place text and no strength is required.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-021 | A place is enough | user saves with only a place chosen | the Body feelings is saved |
| BF-040 | Empty form saves | user saves with no place chosen and nothing written | the Body feelings is saved with no places and no strength |
| BF-041 | Strength alone | user saves with a strength chosen and no place | the Body feelings is saved with that strength and no places |

### Requirement: Each thought has one Body feelings, edited in place
A thought SHALL have at most one Body feelings. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved places, the text of each, and the strength. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Body feelings.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-023 | First save | user saves a Body feelings for a thought that has none | the thought now has a Body feelings |
| BF-024 | Reopen | user chooses a thought that has a Body feelings | the form opens with its saved places, the text of each, and the strength |
| BF-025 | Save again | user changes the form and saves again | the thought still has one Body feelings, with the new values |
| BF-026 | Leave unsaved | user changes the form and leaves without saving | the saved Body feelings keeps its earlier values |
| BF-027 | Thought deleted | user deletes a thought that has a Body feelings | its Body feelings is deleted too |
| BF-028 | Doneness shown | a thought has a Body feelings | the Body feelings picker shows its doneness as m/n done |
