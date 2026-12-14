# data-backup Specification

## Purpose

Lets the user save everything they have recorded to a file of their own and bring it back later, so their work survives a new phone or a reinstall without any account or network.

## Requirements

### Requirement: Export saves a backup file
Export data SHALL open Android's save dialog suggesting the name `lumi-backup-YYYY-MM-DD.json` with today's date, write the backup to the place the user chooses, and then show "Backup saved". Export SHALL NOT change any stored data, and SHALL work when nothing has been recorded yet.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-001 | Suggested name | user taps Export data on 9 December 2026 | the save dialog suggests lumi-backup-2026-12-09.json |
| DB-002 | Saved | user chooses a place | the file is written there and Backup saved is shown |
| DB-003 | Dialog closed | user closes the save dialog without choosing | nothing is written and no message is shown |
| DB-004 | Cannot write | the file cannot be written | Could not save the backup is shown and stored data is unchanged |
| DB-005 | Data untouched | an export finishes | the thoughts, ratings and exercises are exactly as before |
| DB-006 | Nothing recorded | no thought has been captured | a file with empty lists is still saved |

### Requirement: The backup is one JSON file with everything
The backup file SHALL be one JSON file with an `app` marker of lumi, a `formatVersion` of 1, the time it was exported, and the lists of thoughts, belief ratings, exercise records, supplement items (including the Coping kit's methods and Knowing yourself's Good, Neutral, and Bad entries), diary entries, exposures, daily basics and exposure comparisons, with every stored field, including ids, so each rating, record, exposure and comparison stays tied to its parent. Saved exercise answers SHALL be kept exactly as stored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-007 | Contents | user exports | the file has the app marker, formatVersion 1, the export time and the eight lists |
| DB-008 | Links kept | a thought has two ratings and a Detective record | the file's rating and record entries carry that thought's id |
| DB-009 | Round trip | user exports, deletes everything and imports that file | the thoughts, ratings, priorities, times, exercise answers and supplement items are the same as before |
| DB-032 | Lines in order | Knowing yourself holds Kind under Good, Quiet under Neutral, and Overthinks under Bad, then the user exports, deletes everything and imports | Knowing yourself lists Kind under Good, Quiet under Neutral, and Overthinks under Bad in that order |
| DB-033 | Diary round trip | the Diary holds 8 December with mood Good and text, and 9 December with mood Bad and no text, then the user exports, deletes everything and imports | both days come back with the same mood, text and day |
| DB-042 | Exposure round trip | a thought has an exposure on 8 December with score 9 and a note and another on 5 December with score 4 and no note, then the user exports, deletes everything and imports | both exposures come back on the same thought, day, score and note |
| DB-057 | Daily basics round trip | 8 December has sleep 7.5 h, movement Active, eating Good and notes, and 9 December has only sleep 6 h, then the user exports, deletes everything and imports | both days come back with the exact same sleep, movement, eating, notes and day |
| DB-069 | Exposure comparison round trip | an exposure has a Detective comparison with text It went calmer than expected, then the user exports, deletes everything and imports | the comparison comes back on the same exposure and exercise with the same text |
| DB-076 | Legacy backup compatibility | user imports an older backup whose things_i_like items have no category | all imported lines appear under Good in Knowing yourself in their saved order |

### Requirement: Import checks the file before anything changes
Import data SHALL open Android's file dialog for a JSON file and SHALL check the chosen file before asking or changing anything: that it is a Lumi backup, that its `formatVersion` is supported, and that its data is sound. An unusable file SHALL show a message that names the problem and SHALL change nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-010 | Not JSON | user picks a file that is not JSON | This is not a Lumi backup file is shown |
| DB-011 | Not a Lumi file | user picks JSON without the lumi app marker | This is not a Lumi backup file is shown |
| DB-012 | Newer version | the file's formatVersion is higher than the app supports | This backup was made by a newer version of Lumi is shown |
| DB-013 | Damaged data | the file has a missing field, a rating outside 0 to 10 or a record whose thought is not in the file | This backup file is damaged is shown |
| DB-014 | Nothing changed | any of those messages is shown | the stored thoughts, ratings and exercises are unchanged |
| DB-015 | Dialog closed | user closes the file dialog without choosing | nothing happens |

### Requirement: Import asks before replacing
After a file passes the checks, Import data SHALL show a confirmation modal titled "Replace everything?" that names the file, says how many thoughts it holds, says current data will be replaced and that this cannot be undone, with Cancel and Replace. Nothing SHALL change before the user taps Replace.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-016 | Asks first | a valid file with 12 thoughts is chosen | the Replace everything modal names the file, says 12 thoughts and that current data will be replaced, and that it cannot be undone |
| DB-017 | Short modal | the modal is shown | it has a title, one short paragraph and the buttons Cancel and Replace, and no other advice |
| DB-018 | Cancelled | user taps Cancel | nothing is changed and Settings is shown |
| DB-019 | Tapped outside | user taps outside the modal or goes back | it closes and nothing is changed |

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

### Requirement: Import ignores fields it does not know
When reading a backup, the app SHALL use only the fields it knows and SHALL ignore any other field on a thought, a belief rating or an exercise record. A backup made before a field was removed, such as `happenedAt`, SHALL still import, and its thoughts SHALL show their saved time.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-025 | Unknown fields ignored | a backup has an extra field on a thought, on a rating and on an exercise record | it imports and loads the same thoughts, ratings and records as without the extra fields |
| DB-026 | Older backup | a backup made before this change still has happenedAt on each thought | it imports and each thought shows its saved time |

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

### Requirement: Records of an exercise Lumi no longer has are left out on import
When reading a backup, the app SHALL leave out every exercise record of Predict and test, an exercise Lumi no longer has, and import the rest. Such records SHALL NOT make a backup count as damaged, and SHALL NOT be stored or exported again.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-052 | Old backup imports | a backup made before this change holds a Predict and test record and a Detective record | it imports, the Detective is restored and no Predict and test is stored |
| DB-053 | Not exported again | such a backup was imported and the user exports a new one | the new file holds no Predict and test record |
| DB-054 | Rest of the thought kept | a thought's only exercise record in the file is a Predict and test | the thought is imported with its ratings and its other data |

### Requirement: The theme choice is not part of the backup
A backup SHALL NOT contain the theme choice, and importing a backup SHALL leave the theme choice as it is. The choice is a preference of this phone, not the user's data.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-055 | Export has no theme | the theme choice is Dark and the user exports | the file holds no theme choice |
| DB-056 | Import keeps the choice | the theme choice is Dark and the user imports a backup | the choice is still Dark after the import |

### Requirement: A backup made before daily basics still imports
The daily basics list SHALL be optional when reading a backup. A backup without it SHALL import normally and leave daily basics empty. Missing optional fields (sleep, sleepStart, sleepEnd, movement, eating, or notes) on a daily basics item SHALL default to unset or empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-059 | Older backup | a backup made before daily basics is imported | it imports and every day's Daily basics card says Nothing logged for this day. |
| DB-060 | Optional fields omitted | a daily basics item omits sleepStart, sleepEnd, movement, eating, and note fields | it imports with those fields unset or empty |

### Requirement: Daily basics in a backup are checked
Before anything changes, the app SHALL check each daily basics item: it needs an id, a valid `YYYY-MM-DD` day, and timestamps; ids and days SHALL be unique; sleep (when present) SHALL be greater than 0 and at most 24 hours; optional `sleepStart` and `sleepEnd` (when present) SHALL be integers with `sleepEnd > sleepStart`; movement (when present) SHALL be one of none, light, active; eating (when present) SHALL be one of bad, okay, good. Invalid files SHALL show "This backup file is damaged" and change nothing. Unknown fields SHALL be ignored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-061 | Invalid sleep | a daily basics item has sleep 0, -1, or 25 | This backup file is damaged is shown and nothing changes |
| DB-077 | Non-half-hour sleep and sleep times round trip | a daily basics item has sleep 7.33 with sleepStart and sleepEnd timestamps | it exports and imports cleanly with exact sleepHours, sleepStart, and sleepEnd preserved |
| DB-062 | Invalid movement or eating | a daily basics item has movement intense or eating great | This backup file is damaged is shown and nothing changes |
| DB-063 | Impossible or duplicate day | a daily basics item has day 2026-02-30 or two items share 2026-12-08 | This backup file is damaged is shown and nothing changes |
| DB-064 | Missing or mistyped field | a daily basics item has no id or a sleep value written as text | This backup file is damaged is shown and nothing changes |
| DB-065 | Unknown field ignored | a daily basics item has an extra unknown field | it imports and loads the same daily basics item as without the field |

### Requirement: Legacy Brace yourself records are split on import
When reading a backup whose Brace yourself record holds legacy outcome fields (worst, best, or likely) and no solutions list, the app SHALL split it on import into a Predict the outcome record (when any outcome field has text, or when all four legacy fields are empty, provided the thought has no Predict the outcome record in the file) and a Brace yourself record holding only the action with empty solutions (when the action has text).

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-066 | Legacy record with both action and outcomes | a backup holds a legacy Brace yourself record with action and worst filled | import stores a Predict the outcome record with the worst answer and a Brace yourself record with the action and empty solutions |
| DB-067 | Legacy record with outcomes only | a backup holds a legacy Brace yourself record with only worst filled and empty action | import stores a Predict the outcome record with the worst answer and leaves Brace yourself unattempted |
| DB-068 | Legacy record with action only | a backup holds a legacy Brace yourself record with only action filled and empty outcomes | import stores a Brace yourself record with the action and leaves Predict the outcome unattempted |

### Requirement: A backup made before exposure comparisons still imports
The `exposureComparisons` list SHALL be optional when reading a backup. A backup without it SHALL import normally and leave exposure comparisons empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-070 | Older backup without comparisons | a backup made before exposure comparisons is imported | it imports normally and every exposure has no comparisons |

### Requirement: Exposure comparisons in a backup are checked
Before anything changes, the app SHALL check each exposure comparison: it needs an integer id, an `exposureId` referencing an exposure in the file, an `exercise` key string, a non-empty `text` string, and timestamps; ids and `(exposureId, exercise)` pairs SHALL be unique. Comparisons for retired exercises (such as Predict and test) SHALL be left out on import. Invalid items SHALL show "This backup file is damaged" and change nothing. Unknown fields SHALL be ignored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-071 | Unknown exposure | an exposure comparison references an exposureId not in the file | This backup file is damaged is shown and nothing changes |
| DB-072 | Duplicate id or pair | two exposure comparisons share an id or share the same exposureId and exercise | This backup file is damaged is shown and nothing changes |
| DB-073 | Missing or mistyped field | an exposure comparison has no text, empty text, or a non-integer exposureId | This backup file is damaged is shown and nothing changes |
| DB-074 | Retired exercise omitted | a backup holds a comparison for Predict and test alongside a Detective comparison | it imports the Detective comparison and drops the Predict and test comparison |
| DB-075 | Unknown field ignored | an exposure comparison has an extra unknown field | it imports and loads the same comparison as without the field |
