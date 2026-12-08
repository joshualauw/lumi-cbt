# Spec Delta

## MODIFIED Requirements

### Requirement: Thoughts not yet done come first
The dropdown SHALL list thoughts that do not yet have this exercise first, newest first by when they happened, and then thoughts that already have it, newest first by when they happened. Whether a thought is done SHALL outrank how new it is.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ET-004 | Newest first | two thoughts without this exercise happened at different times | the one that happened later is listed above the other |
| ET-005 | Done goes below | a newer thought already has this exercise and an older one does not | the older thought is listed above the newer one |
| ET-006 | Done newest first | two thoughts with this exercise happened at different times | the one that happened later is listed above the other, below every thought without it |
| ET-007 | Moves down once done | user finishes this exercise on a thought and returns to the dropdown | that thought is now listed among the done thoughts |
| ET-016 | Order follows when it happened | a thought saved later happened earlier than another thought without this exercise | it is listed below that thought |
