# Spec Delta

## ADDED Requirements

### Requirement: The theme choice is not part of the backup
A backup SHALL NOT contain the theme choice, and importing a backup SHALL leave the theme choice as it is. The choice is a preference of this phone, not the user's data.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-055 | Export has no theme | the theme choice is Dark and the user exports | the file holds no theme choice |
| DB-056 | Import keeps the choice | the theme choice is Dark and the user imports a backup | the choice is still Dark after the import |
