# Spec Delta

## MODIFIED Requirements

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
