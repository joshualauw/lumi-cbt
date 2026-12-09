# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: The plan and the prediction are required`
- TO: `### Requirement: Nothing is required to save`

## MODIFIED Requirements

### Requirement: Nothing is required to save
Predict and test SHALL be saved whatever is filled in, including an empty form. Each text SHALL be saved trimmed, and a text of only spaces SHALL be saved as empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-008 | Plan and prediction are enough | user saves with both filled and the switch off | the Predict and test is saved with both texts trimmed |
| PA-030 | Empty form saves | user saves with nothing filled in | the Predict and test is saved with no plan, no prediction and the switch off |
| PA-031 | One part alone | user saves with only the test plan filled | the Predict and test is saved with that plan and no prediction |
| PA-032 | Spaces only | user saves with only spaces in the plan or the prediction | that text is saved as empty |

### Requirement: I tested it reveals what happened
Turning on the I tested it switch SHALL show a multi-line "What actually happened?" field and the question "Was your prediction right?" with three boxes side by side: As predicted, Partly and Not as predicted, none chosen at first. Turning the switch off SHALL hide both. While the switch is on, both the field and the question SHALL be optional.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-009 | Switch on | user turns on I tested it | the What actually happened field and the three boxes appear, with none chosen |
| PA-010 | Switch off | user turns the switch off again | the field and the boxes are gone |
| PA-012 | Prediction question optional | user saves with the switch on, what happened filled and no box chosen | the Predict and test is saved with no answer to the prediction question |
| PA-013 | Saved when on | user saves with the switch on, what happened filled and Partly chosen | the Predict and test is saved with that text and Partly |
| PA-033 | Result optional | user saves with the switch on and What actually happened empty | the Predict and test is saved with the switch on and no result |

### Requirement: Each thought has one Predict and test, edited in place
A thought SHALL have at most one Predict and test. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved texts, the switch as saved and, when it is on, what happened and the prediction answer. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Predict and test.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-016 | First save | user saves a Predict and test for a thought that has none | the thought now has a Predict and test |
| PA-017 | Reopen | user chooses a thought that has a Predict and test | the form opens with its saved plan and prediction, and with the switch on and the result filled if it was saved that way |
| PA-018 | Add the result later | user reopens a saved Predict and test, turns on I tested it, writes what happened and saves | the thought still has one Predict and test, now with the result |
| PA-019 | Save again | user changes the form and saves again | the thought still has one Predict and test, with the new values |
| PA-020 | Leave unsaved | user changes the form and leaves without saving | the saved Predict and test keeps its earlier values |
| PA-021 | Thought deleted | user deletes a thought that has a Predict and test | its Predict and test is deleted too |
| PA-022 | Doneness shown | a thought has a Predict and test, with or without a result | the Predict and test picker shows its doneness as m/n done |
