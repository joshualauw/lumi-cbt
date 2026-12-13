# exposure-comparisons Specification

## Purpose

Lets the user compare an individual exposure against each attempted exercise on its parent thought, recording how reality compared with what they worked through beforehand.

## Requirements

### Requirement: Exposure detail lists attempted exercises for comparison
Exposure detail SHALL show an "Exercise comparisons" section listing only exercises that have a saved record on the parent thought, in exercise catalog order. Each row SHALL show the exercise's icon, its name, a status indicating whether it has been compared, and the saved "How it compared" text underneath when present. When the parent thought has no saved exercises, the section SHALL say "No exercises attempted on this thought yet."

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EC-001 | Only attempted exercises listed | parent thought has saved Control check and Detective records only | Exercise comparisons lists Control check and Detective in catalog order and hides unattempted exercises |
| EC-002 | Uncompared row | Detective has no comparison on this exposure | its row shows the Detective icon, Detective, and a Not compared status with no comparison text below |
| EC-003 | Compared row shows text | Detective has a saved comparison on this exposure | its row shows the Detective icon, Detective, a Compared status, and the saved How it compared text underneath |
| EC-004 | No attempted exercises | parent thought has no saved exercise records | the section says No exercises attempted on this thought yet. |
| EC-005 | Row opens comparison screen | user taps an attempted exercise row on Exposure detail | the Comparison screen opens for that exposure and exercise |

### Requirement: Comparison screen shows parent exercise content above the Comparison section
The Comparison screen SHALL show the exercise's name in the app bar with no info, edit, or delete actions. Its body SHALL show the parent thought card and the exercise's read-only answers matching its view screen. Below a distinct vertical gap after the exercise content, it SHALL show a "Comparison" section heading containing the exposure's date, score as "n/10", and note when present, a "How it compared" multiline field, and a Save button.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EC-006 | App bar has no view actions | user opens the Comparison screen for Detective | the app bar reads Detective and shows no info, edit, or delete icons |
| EC-007 | Parent thought and exercise content | user opens the Comparison screen for a saved Control check | the thought card and the saved Control check answers are shown read-only matching Control check view |
| EC-008 | Works for every exercise type | user opens the Comparison screen for Body feelings, Detective, Predict the outcome, or Brace yourself | each exercise's read-only sections match its view screen |
| EC-009 | Separate Comparison section | user scrolls below the exercise content | a gap separates the exercise content from a Comparison section heading containing the exposure details, How it compared input, and Save button |
| EC-010 | Exposure with note | the exposure has date 8 December 2026, score 8, and note Went fine | the Comparison section shows the exposure date, 8/10, and Went fine above How it compared |
| EC-011 | Exposure without note | the exposure has date 8 December 2026, score 8, and no note | the Comparison section shows the exposure date and 8/10 with no empty note block |
| EC-012 | Existing comparison prefilled | a comparison was already saved for this exposure and exercise | How it compared starts filled with the saved text |
| EC-013 | No belief rating shown | the Comparison screen is shown | the parent thought's belief rating is not shown |

### Requirement: Saving and clearing a comparison persists directly
The Comparison screen SHALL edit and save directly without a separate edit mode. Tapping Save with non-empty text SHALL save the trimmed "How it compared" text for that exposure and exercise, keeping any original created time on updates, and return to Exposure detail. Tapping Save with empty or whitespace-only text SHALL remove any saved comparison for that exposure and exercise and return to Exposure detail. Going back without saving SHALL leave stored data unchanged.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EC-014 | Save new comparison | user writes It went better than predicted and taps Save | the comparison is saved, Exposure detail returns, and the row shows Compared with that text |
| EC-015 | Update existing comparison | user edits an existing comparison and taps Save | the new text replaces the old text and keeps its original created time |
| EC-016 | Clear comparison | user clears How it compared to blank or spaces only and taps Save | the comparison record is deleted and the row on Exposure detail returns to Not compared |
| EC-017 | Back discards changes | user types into How it compared and presses Back without saving | nothing is saved or changed |
| EC-018 | Separate per exposure | two exposures on different days belong to the same thought | saving a comparison on one exposure does not change or appear on the other exposure |

### Requirement: Comparisons follow their exposure and exercise
Deleting an exposure or its parent thought SHALL delete all comparisons belonging to that exposure. Deleting an exercise record on the parent thought SHALL delete all comparisons for that thought's exposures and that exercise. Editing an exercise's answers SHALL keep existing comparisons intact and show the updated exercise content when opened.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EC-019 | Exposure deleted | an exposure with two comparisons is deleted | none of its comparisons remains stored |
| EC-020 | Thought deleted | a thought whose exposures have comparisons is deleted | none of those comparisons remains stored |
| EC-021 | Exercise deleted | Detective is deleted from a thought that has an exposure with a Detective comparison | that Detective comparison is deleted and Exposure detail no longer lists Detective |
| EC-022 | Exercise edited | user updates Detective answers on the parent thought | existing Detective comparisons remain and show the updated Detective answers |
| EC-023 | Missing target closes screen | the exposure or exercise record is missing when Comparison screen is open | the screen closes cleanly without crashing |

### Requirement: Exercise comparisons are accessible
Each exercise comparison row on Exposure detail and the Save button on the Comparison screen SHALL be at least 48 high. Each comparison row SHALL be announced as a button with the exercise name, its compared status, and its saved comparison text when present.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EC-024 | Touch targets | Exposure detail and Comparison screen are shown | each exercise comparison row and the Save button are at least 48 high |
| EC-025 | Spoken comparison row | a screen reader reaches a compared Detective row | it announces Detective, Compared, and the saved comparison text as a button |
| EC-026 | Spoken uncompared row | a screen reader reaches an uncompared Control check row | it announces Control check and Not compared as a button |
