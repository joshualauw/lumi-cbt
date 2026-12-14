# Spec Delta

## MODIFIED Requirements

### Requirement: Sleep hours are bucketed into a three-step score
The Mood summary SHALL group Daily basics sleep hours into three continuous buckets: Good (score 3) for 7.0 to 9.0 hours inclusive, Okay (score 2) for 6.0 up to 7.0 hours (exclusive) or over 9.0 up to 10.0 hours inclusive, and Poor (score 1) for under 6.0 hours or over 10.0 hours.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-010 | Good sleep boundaries | sleep is logged as 7.0 h, 8.0 h, or 9.0 h | each is classified as Good with score 3 |
| SU-011 | Okay sleep boundaries | sleep is logged as 6.0 h, 6.75 h, 9.25 h, or 10.0 h | each is classified as Okay with score 2 |
| SU-012 | Poor sleep boundaries | sleep is logged as 1.0 h, 5.9 h, 10.1 h, or 12.0 h | each is classified as Poor with score 1 |
