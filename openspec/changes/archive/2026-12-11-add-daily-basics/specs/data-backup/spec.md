# Spec Delta

## MODIFIED Requirements

### Requirement: The backup is one JSON file with everything
The backup file SHALL be one JSON file with an `app` marker of lumi, a `formatVersion` of 1, the time it was exported, and the lists of thoughts, belief ratings, exercise records, supplement items (the Coping kit's methods and the Things I like about me lines), diary entries, exposures and daily basics, with every stored field, including ids, so each rating, record and exposure stays tied to its thought. Saved exercise answers SHALL be kept exactly as stored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-007 | Contents | user exports | the file has the app marker, formatVersion 1, the export time and the seven lists |
| DB-008 | Links kept | a thought has two ratings and a Detective record | the file's rating and record entries carry that thought's id |
| DB-009 | Round trip | user exports, deletes everything and imports that file | the thoughts, ratings, priorities, times, exercise answers and supplement items are the same as before |
| DB-032 | Lines in order | Things I like about me holds Kind, Funny and Patient, then the user exports, deletes everything and imports | Things I like about me lists Kind, Funny and Patient in that order |
| DB-033 | Diary round trip | the Diary holds 8 December with mood Good and text, and 9 December with mood Bad and no text, then the user exports, deletes everything and imports | both days come back with the same mood, text and day |
| DB-042 | Exposure round trip | a thought has an exposure on 8 December with score 9 and a note and another on 5 December with score 4 and no note, then the user exports, deletes everything and imports | both exposures come back on the same thought, day, score and note |
| DB-057 | Daily basics round trip | 8 December has sleep 7.5 h, movement Active, eating Good and notes, and 9 December has only sleep 6 h, then the user exports, deletes everything and imports | both days come back with the exact same sleep, movement, eating, notes and day |

### Requirement: Import replaces everything at once
When the user taps Replace, the app SHALL remove every stored thought, belief rating, exercise record, supplement item, diary entry, exposure and daily basics log and load the file's contents in one step, so that either all of it happens or none of it does. It SHALL then show "Imported n thoughts", n being the number of thoughts loaded. If loading fails, the previous data SHALL remain and "Could not import the backup" SHALL be shown.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-020 | Replaced | user taps Replace | the Thoughts list shows exactly the file's thoughts and none of the old ones |
| DB-021 | Message | the import finishes | Imported 12 thoughts is shown |
| DB-022 | Exercises restored | the file holds a Detective record | that thought's detail shows the Detective card with its doneness |
| DB-023 | Ratings restored | the file holds a thought rated 7 and later 4 | the thought shows 4 as current and its history shows both |
| DB-024 | All or nothing | loading fails partway | the previous thoughts, ratings, exercises, coping methods, diary entries, exposures and daily basics are all still there and Could not import the backup is shown |
| DB-030 | Coping methods replaced | the kit holds Old method and the file holds New method | after Replace the Coping kit shows New method and not Old method |
| DB-034 | Diary replaced | the Diary holds an entry for 8 December and the file holds one for 3 December | after Replace the Diary shows 3 December and not 8 December |
| DB-043 | Exposures replaced | a thought has an exposure on 8 December and the file holds one for its thoughts on 3 December | after Replace the Diary shows the exposure on 3 December and not on 8 December |
| DB-058 | Daily basics replaced | the Diary holds daily basics for 8 December and the file holds daily basics for 3 December | after Replace the Diary shows daily basics for 3 December and not 8 December |

## ADDED Requirements

### Requirement: A backup made before daily basics still imports
The daily basics list SHALL be optional when reading a backup. A backup without it SHALL import normally and leave daily basics empty. Missing optional fields (sleep, movement, eating, or notes) on a daily basics item SHALL default to unset or empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-059 | Older backup | a backup made before daily basics is imported | it imports and every day's Daily basics card says Nothing logged for this day. |
| DB-060 | Optional fields omitted | a daily basics item omits movement, eating, and note fields | it imports with those fields unset or empty |

### Requirement: Daily basics in a backup are checked
Before anything changes, the app SHALL check each daily basics item: it needs an id, a valid `YYYY-MM-DD` day, and timestamps; ids and days SHALL be unique; sleep (when present) SHALL be from 1.0 to 12.0 in 0.5 steps; movement (when present) SHALL be one of none, light, active; eating (when present) SHALL be one of bad, okay, good. Invalid files SHALL show "This backup file is damaged" and change nothing. Unknown fields SHALL be ignored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-061 | Invalid sleep | a daily basics item has sleep 0.5, 12.5, or 7.3 | This backup file is damaged is shown and nothing changes |
| DB-062 | Invalid movement or eating | a daily basics item has movement intense or eating great | This backup file is damaged is shown and nothing changes |
| DB-063 | Impossible or duplicate day | a daily basics item has day 2026-02-30 or two items share 2026-12-08 | This backup file is damaged is shown and nothing changes |
| DB-064 | Missing or mistyped field | a daily basics item has no id or a sleep value written as text | This backup file is damaged is shown and nothing changes |
| DB-065 | Unknown field ignored | a daily basics item has an extra unknown field | it imports and loads the same daily basics item as without the field |
