# Spec Delta

## MODIFIED Requirements

### Requirement: Every rating is kept
Each saved rating SHALL be kept with the moment it was given. A rescore SHALL never change or remove an earlier rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| RE-009 | History kept | a thought rated 7 at capture is rescored to 4 | it has two ratings, 7 and then 4, each with the moment it was given |
