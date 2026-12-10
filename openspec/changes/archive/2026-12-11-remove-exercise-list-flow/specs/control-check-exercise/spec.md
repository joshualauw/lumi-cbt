# Spec Delta

## MODIFIED Requirements

### Requirement: Each thought has one Control check, edited in place
A thought SHALL have at most one Control check. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved values. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Control check.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CC-013 | First save | user saves a Control check for a thought that has none | the thought now has a Control check |
| CC-014 | Reopen | user opens the form for a thought that has a Control check | the form opens with its saved choice and texts |
| CC-015 | Save again | user changes the form and saves again | the thought still has one Control check, with the new values |
| CC-016 | Leave unsaved | user changes the form and leaves without saving | the saved Control check keeps its earlier values |
| CC-017 | Thought deleted | user deletes a thought that has a Control check | its Control check is deleted too |
