# Spec Delta

## MODIFIED Requirements

### Requirement: Thoughts not fully done come first
The dropdown SHALL list thoughts that are not fully done for this exercise first, newest first by when they were saved, and then thoughts that are fully done, newest first by when they were saved. Whether a thought is fully done SHALL outrank how new it is. A thought with some parts filled is not fully done.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ET-004 | Newest first | two thoughts that are not fully done were saved at different times | the one saved later is listed above the other |
| ET-005 | Fully done goes below | a newer thought is fully done for this exercise and an older one is not | the older thought is listed above the newer one |
| ET-006 | Fully done newest first | two thoughts that are fully done were saved at different times | the one saved later is listed above the other, below every thought not fully done |
| ET-007 | Moves down once complete | user fills the last part of this exercise on a thought and returns to the dropdown | that thought is now listed among the fully done thoughts |
| ET-022 | Partly done stays up | a thought has this exercise partly filled and another thought is fully done | the partly done thought is listed above the fully done one, whichever is newer |
