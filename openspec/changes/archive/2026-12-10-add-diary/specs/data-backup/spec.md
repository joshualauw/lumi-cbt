# Spec Delta

## MODIFIED Requirements

### Requirement: The backup is one JSON file with everything
The backup file SHALL be one JSON file with an `app` marker of lumi, a `formatVersion` of 1, the time it was exported, and the lists of thoughts, belief ratings, exercise records, supplement items (the Coping kit's methods and the Things I like lines) and diary entries, with every stored field, including ids, so each rating and record stays tied to its thought. Saved exercise answers SHALL be kept exactly as stored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-007 | Contents | user exports | the file has the app marker, formatVersion 1, the export time and the five lists |
| DB-008 | Links kept | a thought has two ratings and a Detective record | the file's rating and record entries carry that thought's id |
| DB-009 | Round trip | user exports, deletes everything and imports that file | the thoughts, ratings, priorities, times, exercise answers and supplement items are the same as before |
| DB-032 | Lines in order | Things I like holds Kind, Funny and Patient, then the user exports, deletes everything and imports | Things I like lists Kind, Funny and Patient in that order |
| DB-033 | Diary round trip | the Diary holds 8 December with mood Good and text, and 9 December with mood Bad and no text, then the user exports, deletes everything and imports | both days come back with the same mood, text and day |

### Requirement: Import replaces everything at once
When the user taps Replace, the app SHALL remove every stored thought, belief rating, exercise record, supplement item and diary entry and load the file's contents in one step, so that either all of it happens or none of it does. It SHALL then show "Imported n thoughts", n being the number of thoughts loaded. If loading fails, the previous data SHALL remain and "Could not import the backup" SHALL be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-020 | Replaced | user taps Replace | the Thoughts list shows exactly the file's thoughts and none of the old ones |
| DB-021 | Message | the import finishes | Imported 12 thoughts is shown |
| DB-022 | Exercises restored | the file holds a Detective record | that thought's detail shows the Detective card with its doneness |
| DB-023 | Ratings restored | the file holds a thought rated 7 and later 4 | the thought shows 4 as current and its history shows both |
| DB-024 | All or nothing | loading fails partway | the previous thoughts, ratings, exercises, coping methods and diary entries are all still there and Could not import the backup is shown |
| DB-030 | Coping methods replaced | the kit holds Old method and the file holds New method | after Replace the Coping kit shows New method and not Old method |
| DB-034 | Diary replaced | the Diary holds an entry for 8 December and the file holds one for 3 December | after Replace the Diary shows 3 December and not 8 December |

## ADDED Requirements

### Requirement: A backup made before the diary still imports
The diary entries list SHALL be optional when reading a backup. A backup without it SHALL import normally and leave the Diary empty. An entry SHALL have an id, a day, a mood and timestamps, and its text SHALL default to empty when missing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-035 | Older backup | a backup made before the diary is imported | it imports and the Diary is empty |
| DB-036 | Text optional | a diary entry in the file has no text field | it imports with empty text |

### Requirement: Diary entries in a backup are checked
Before anything changes, the app SHALL check each diary entry: it needs an id, a day written as YYYY-MM-DD that is a real calendar date, and a mood that is a whole number from 0 to 5; ids and days SHALL be unique and every field SHALL have its expected type. A file that fails SHALL show "This backup file is damaged" and change nothing. Other fields SHALL be ignored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-037 | Mood out of range | an entry has mood 6 or -1 | This backup file is damaged is shown and nothing changes |
| DB-038 | Impossible day | an entry has the day 2026-02-30 or the text December 8 | This backup file is damaged is shown and nothing changes |
| DB-039 | Day used twice | two entries have the day 2026-12-08 | This backup file is damaged is shown and nothing changes |
| DB-040 | Missing or mistyped field | an entry has no id, or a mood written as text | This backup file is damaged is shown and nothing changes |
| DB-041 | Unknown field ignored | an entry has an extra field | it imports and loads the same entry as without the field |
