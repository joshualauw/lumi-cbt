# Spec Delta

## MODIFIED Requirements

### Requirement: The backup is one JSON file with everything
The backup file SHALL be one JSON file with an `app` marker of lumi, a `formatVersion` of 1, the time it was exported, and the lists of thoughts, belief ratings, exercise records, supplement items (the Coping kit's methods and the Things I like about me lines), diary entries and exposures, with every stored field, including ids, so each rating, record and exposure stays tied to its thought. Saved exercise answers SHALL be kept exactly as stored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-007 | Contents | user exports | the file has the app marker, formatVersion 1, the export time and the six lists |
| DB-008 | Links kept | a thought has two ratings and a Detective record | the file's rating and record entries carry that thought's id |
| DB-009 | Round trip | user exports, deletes everything and imports that file | the thoughts, ratings, priorities, times, exercise answers and supplement items are the same as before |
| DB-032 | Lines in order | Things I like about me holds Kind, Funny and Patient, then the user exports, deletes everything and imports | Things I like about me lists Kind, Funny and Patient in that order |
| DB-033 | Diary round trip | the Diary holds 8 December with mood Good and text, and 9 December with mood Bad and no text, then the user exports, deletes everything and imports | both days come back with the same mood, text and day |
| DB-042 | Exposure round trip | a thought has an exposure on 8 December with score 9 and a note and another on 5 December with score 4 and no note, then the user exports, deletes everything and imports | both exposures come back on the same thought, day, score and note |
