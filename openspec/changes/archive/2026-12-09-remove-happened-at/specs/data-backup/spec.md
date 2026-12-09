# Spec Delta

## ADDED Requirements

### Requirement: Import ignores fields it does not know
When reading a backup, the app SHALL use only the fields it knows and SHALL ignore any other field on a thought, a belief rating or an exercise record. A backup made before a field was removed, such as `happenedAt`, SHALL still import, and its thoughts SHALL show their saved time.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-025 | Unknown fields ignored | a backup has an extra field on a thought, on a rating and on an exercise record | it imports and loads the same thoughts, ratings and records as without the extra fields |
| DB-026 | Older backup | a backup made before this change still has happenedAt on each thought | it imports and each thought shows its saved time |
