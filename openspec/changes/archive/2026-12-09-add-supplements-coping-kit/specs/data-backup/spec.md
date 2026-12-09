# Spec Delta

## MODIFIED Requirements

### Requirement: The backup is one JSON file with everything
The backup file SHALL be one JSON file with an `app` marker of lumi, a `formatVersion` of 1, the time it was exported, and the lists of thoughts, belief ratings, exercise records and coping methods with every stored field, including ids, so each rating and record stays tied to its thought. Saved exercise answers SHALL be kept exactly as stored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-007 | Contents | user exports | the file has the app marker, formatVersion 1, the export time and the four lists |
| DB-008 | Links kept | a thought has two ratings and a Detective record | the file's rating and record entries carry that thought's id |
| DB-009 | Round trip | user exports, deletes everything and imports that file | the thoughts, ratings, priorities, times, exercise answers and coping methods are the same as before |

### Requirement: Import replaces everything at once
When the user taps Replace, the app SHALL remove every stored thought, belief rating, exercise record and coping method and load the file's contents in one step, so that either all of it happens or none of it does. It SHALL then show "Imported n thoughts", n being the number of thoughts loaded. If loading fails, the previous data SHALL remain and "Could not import the backup" SHALL be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-020 | Replaced | user taps Replace | the Thoughts list shows exactly the file's thoughts and none of the old ones |
| DB-021 | Message | the import finishes | Imported 12 thoughts is shown |
| DB-022 | Exercises restored | the file holds a Detective record | that thought's detail shows the Detective card with its doneness |
| DB-023 | Ratings restored | the file holds a thought rated 7 and later 4 | the thought shows 4 as current and its history shows both |
| DB-024 | All or nothing | loading fails partway | the previous thoughts, ratings, exercises and coping methods are all still there and Could not import the backup is shown |
| DB-030 | Coping methods replaced | the kit holds Old method and the file holds New method | after Replace the Coping kit shows New method and not Old method |

## ADDED Requirements

### Requirement: A backup made before coping methods still imports
The coping methods list SHALL be optional when reading a backup. A backup without it SHALL import normally and leave the Coping kit empty. A coping method SHALL have a name, which may be any text, and details that default to empty when missing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-027 | Older backup | a backup made before coping methods is imported | it imports and the Coping kit is empty |
| DB-028 | Details optional | a coping method in the file has no details field | it imports with empty details |

### Requirement: Coping methods in a backup are checked
Before anything changes, the app SHALL check each coping method in the backup: it needs an id and a name, ids SHALL be unique, and every field SHALL have its expected type. A file that fails SHALL show "This backup file is damaged" and change nothing. A coping method whose supplement the app does not know SHALL be kept.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-029 | Damaged coping method | a coping method has no name, a wrongly typed field or an id used twice | This backup file is damaged is shown and nothing changes |
| DB-031 | Unknown supplement kept | a coping method belongs to a supplement the app does not have | the file imports and that item is kept |
