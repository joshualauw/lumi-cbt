# Spec Delta

## ADDED Requirements

### Requirement: Records of an exercise Lumi no longer has are left out on import
When reading a backup, the app SHALL leave out every exercise record of Predict and test, an exercise Lumi no longer has, and import the rest. Such records SHALL NOT make a backup count as damaged, and SHALL NOT be stored or exported again.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-052 | Old backup imports | a backup made before this change holds a Predict and test record and a Detective record | it imports, the Detective is restored and no Predict and test is stored |
| DB-053 | Not exported again | such a backup was imported and the user exports a new one | the new file holds no Predict and test record |
| DB-054 | Rest of the thought kept | a thought's only exercise record in the file is a Predict and test | the thought is imported with its ratings and its other data |
