# Spec Delta

## MODIFIED Requirements

### Requirement: The backup is one JSON file with everything
The backup file SHALL be one JSON file with an `app` marker of lumi, a `formatVersion` of 1, the time it was exported, and the lists of thoughts, belief ratings, exercise records, supplement items (the Coping kit's methods and the Things I like lines), diary entries and exposures, with every stored field, including ids, so each rating, record and exposure stays tied to its thought. Saved exercise answers SHALL be kept exactly as stored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-007 | Contents | user exports | the file has the app marker, formatVersion 1, the export time and the six lists |
| DB-008 | Links kept | a thought has two ratings and a Detective record | the file's rating and record entries carry that thought's id |
| DB-009 | Round trip | user exports, deletes everything and imports that file | the thoughts, ratings, priorities, times, exercise answers and supplement items are the same as before |
| DB-032 | Lines in order | Things I like holds Kind, Funny and Patient, then the user exports, deletes everything and imports | Things I like lists Kind, Funny and Patient in that order |
| DB-033 | Diary round trip | the Diary holds 8 December with mood Good and text, and 9 December with mood Bad and no text, then the user exports, deletes everything and imports | both days come back with the same mood, text and day |
| DB-042 | Exposure round trip | a thought has an exposure on 8 December with score 9 and a note and another on 5 December with score 4 and no note, then the user exports, deletes everything and imports | both exposures come back on the same thought, day, score and note |

### Requirement: Import replaces everything at once
When the user taps Replace, the app SHALL remove every stored thought, belief rating, exercise record, supplement item, diary entry and exposure and load the file's contents in one step, so that either all of it happens or none of it does. It SHALL then show "Imported n thoughts", n being the number of thoughts loaded. If loading fails, the previous data SHALL remain and "Could not import the backup" SHALL be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-020 | Replaced | user taps Replace | the Thoughts list shows exactly the file's thoughts and none of the old ones |
| DB-021 | Message | the import finishes | Imported 12 thoughts is shown |
| DB-022 | Exercises restored | the file holds a Detective record | that thought's detail shows the Detective card with its doneness |
| DB-023 | Ratings restored | the file holds a thought rated 7 and later 4 | the thought shows 4 as current and its history shows both |
| DB-024 | All or nothing | loading fails partway | the previous thoughts, ratings, exercises, coping methods, diary entries and exposures are all still there and Could not import the backup is shown |
| DB-030 | Coping methods replaced | the kit holds Old method and the file holds New method | after Replace the Coping kit shows New method and not Old method |
| DB-034 | Diary replaced | the Diary holds an entry for 8 December and the file holds one for 3 December | after Replace the Diary shows 3 December and not 8 December |
| DB-043 | Exposures replaced | a thought has an exposure on 8 December and the file holds one for its thoughts on 3 December | after Replace the Diary shows the exposure on 3 December and not on 8 December |

## ADDED Requirements

### Requirement: A backup made before exposures still imports
The exposures list SHALL be optional when reading a backup. A backup without it SHALL import normally and leave every thought with no exposures. An exposure SHALL have an id, a thought id, a day, a score and timestamps, and its note SHALL default to empty when missing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-044 | Older backup | a backup made before exposures is imported | it imports and every thought's Exposures section says it has not been faced |
| DB-045 | Note optional | an exposure in the file has no note field | it imports with an empty note |

### Requirement: Exposures in a backup are checked
Before anything changes, the app SHALL check each exposure: it needs an id, the id of a thought in the file, a day written as YYYY-MM-DD that is a real calendar date, and a score that is a whole number from 0 to 10; ids SHALL be unique, a thought SHALL have at most one exposure on a day, and every field SHALL have its expected type. A file that fails SHALL show "This backup file is damaged" and change nothing. Other fields SHALL be ignored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-046 | Score out of range | an exposure has score 11 or -1 | This backup file is damaged is shown and nothing changes |
| DB-047 | Unknown thought | an exposure names a thought that is not in the file | This backup file is damaged is shown and nothing changes |
| DB-048 | Impossible day | an exposure has the day 2026-02-30 or the text December 8 | This backup file is damaged is shown and nothing changes |
| DB-049 | Repeated | two exposures have the same id, or the same thought and day | This backup file is damaged is shown and nothing changes |
| DB-050 | Missing or mistyped field | an exposure has no id, or a score written as text | This backup file is damaged is shown and nothing changes |
| DB-051 | Unknown field ignored | an exposure has an extra field | it imports and loads the same exposure as without the field |
