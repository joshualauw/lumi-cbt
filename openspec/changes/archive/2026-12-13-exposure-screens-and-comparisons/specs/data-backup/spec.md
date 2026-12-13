# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: The backup is one JSON file with everything
The backup file SHALL be one JSON file with an `app` marker of lumi, a `formatVersion` of 1, the time it was exported, and the lists of thoughts, belief ratings, exercise records, supplement items (the Coping kit's methods and the Things I like about me lines), diary entries, exposures, daily basics and exposure comparisons, with every stored field, including ids, so each rating, record, exposure and comparison stays tied to its parent. Saved exercise answers SHALL be kept exactly as stored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-007 | Contents | user exports | the file has the app marker, formatVersion 1, the export time and the eight lists |
| DB-008 | Links kept | a thought has two ratings and a Detective record | the file's rating and record entries carry that thought's id |
| DB-009 | Round trip | user exports, deletes everything and imports that file | the thoughts, ratings, priorities, times, exercise answers and supplement items are the same as before |
| DB-032 | Lines in order | Things I like about me holds Kind, Funny and Patient, then the user exports, deletes everything and imports | Things I like about me lists Kind, Funny and Patient in that order |
| DB-033 | Diary round trip | the Diary holds 8 December with mood Good and text, and 9 December with mood Bad and no text, then the user exports, deletes everything and imports | both days come back with the same mood, text and day |
| DB-042 | Exposure round trip | a thought has an exposure on 8 December with score 9 and a note and another on 5 December with score 4 and no note, then the user exports, deletes everything and imports | both exposures come back on the same thought, day, score and note |
| DB-057 | Daily basics round trip | 8 December has sleep 7.5 h, movement Active, eating Good and notes, and 9 December has only sleep 6 h, then the user exports, deletes everything and imports | both days come back with the exact same sleep, movement, eating, notes and day |
| DB-069 | Exposure comparison round trip | an exposure has a Detective comparison with text It went calmer than expected, then the user exports, deletes everything and imports | the comparison comes back on the same exposure and exercise with the same text |
