# Spec Delta

## ADDED Requirements

### Requirement: Legacy Brace yourself records are split on import
When reading a backup whose Brace yourself record holds legacy outcome fields (worst, best, or likely) and no solutions list, the app SHALL split it on import into a Predict the outcome record (when any outcome field has text, or when all four legacy fields are empty, provided the thought has no Predict the outcome record in the file) and a Brace yourself record holding only the action with empty solutions (when the action has text).

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-066 | Legacy record with both action and outcomes | a backup holds a legacy Brace yourself record with action and worst filled | import stores a Predict the outcome record with the worst answer and a Brace yourself record with the action and empty solutions |
| DB-067 | Legacy record with outcomes only | a backup holds a legacy Brace yourself record with only worst filled and empty action | import stores a Predict the outcome record with the worst answer and leaves Brace yourself unattempted |
| DB-068 | Legacy record with action only | a backup holds a legacy Brace yourself record with only action filled and empty outcomes | import stores a Brace yourself record with the action and leaves Predict the outcome unattempted |
