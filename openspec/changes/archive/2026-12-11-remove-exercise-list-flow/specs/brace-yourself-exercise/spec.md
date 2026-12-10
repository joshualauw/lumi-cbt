# Spec Delta

## MODIFIED Requirements

### Requirement: Each thought has one Brace yourself, edited in place
A thought SHALL have at most one Brace yourself. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved answers. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Brace yourself.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-009 | First save | user saves a Brace yourself for a thought that has none | the thought now has a Brace yourself |
| BY-010 | Reopen | user opens the form for a thought that has a Brace yourself | the form opens with its four saved answers |
| BY-011 | Save again | user changes the form and saves again | the thought still has one Brace yourself, with the new answers |
| BY-012 | Leave unsaved | user changes the form and leaves without saving | the saved Brace yourself keeps its earlier answers |
| BY-013 | Thought deleted | user deletes a thought that has a Brace yourself | its Brace yourself is deleted too |
