# predict-and-test-exercise Specification

## Purpose

Lets the user run the Predict and test exercise on a saved thought: plan a small test, say what they expect to happen, and later record what actually happened. Each thought has one Predict and test, kept as a living record the user can edit.

## Requirements

### Requirement: The form asks for a test plan and a prediction
The Predict and test form SHALL show the chosen thought's situation and anxious thought, read-only, above two multi-line text fields: "What could you do to test this?", with a short hint under it to pick something small and safe, ideally one the therapist knows about, and "What do you think will happen?". Below them SHALL be a switch row labelled "I tested it", off when the form opens for a thought with no Predict and test.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-001 | Form parts | the form opens for a thought with no Predict and test | the thought is shown read-only, then the two text fields and the I tested it switch, which is off |
| PA-002 | Thought is read-only | the form is open | the situation and the anxious thought cannot be changed there |
| PA-003 | Hint | the form is open | a short hint under the test plan field says to pick something small and safe, ideally one the therapist knows about |
| PA-004 | Result hidden at first | the form opens for a thought with no Predict and test | no field about what actually happened is shown |

### Requirement: The plan and the prediction are required
Predict and test SHALL NOT be saved unless both the test plan and the prediction have text. Each text SHALL be saved trimmed, and a text of only spaces SHALL count as empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-005 | Plan missing | user saves with the test plan empty | nothing is saved and a message at the test plan says it is required |
| PA-006 | Prediction missing | user saves with the prediction empty | nothing is saved and a message at the prediction says it is required |
| PA-007 | Spaces only | user saves with only spaces in a required field | the field counts as empty and its message is shown |
| PA-008 | Plan and prediction are enough | user saves with both filled and the switch off | the Predict and test is saved with both texts trimmed |

### Requirement: I tested it reveals what happened
Turning on the I tested it switch SHALL show a multi-line "What actually happened?" field and the question "Was your prediction right?" with three boxes side by side: As predicted, Partly and Not as predicted, none chosen at first. Turning the switch off SHALL hide both. While the switch is on, what actually happened SHALL be required and the prediction question optional.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-009 | Switch on | user turns on I tested it | the What actually happened field and the three boxes appear, with none chosen |
| PA-010 | Switch off | user turns the switch off again | the field and the boxes are gone |
| PA-011 | Result required | user turns the switch on, fills the plan and prediction and saves with What actually happened empty | nothing is saved and a message at that field says to write what happened |
| PA-012 | Prediction question optional | user saves with the switch on, what happened filled and no box chosen | the Predict and test is saved with no answer to the prediction question |
| PA-013 | Saved when on | user saves with the switch on, what happened filled and Partly chosen | the Predict and test is saved with that text and Partly |

### Requirement: The result is saved only while the switch is on
While the I tested it switch is off, neither what actually happened nor the answer to the prediction question SHALL be saved, even if they were filled in earlier. Text typed before turning the switch off SHALL come back if the switch is turned on again before saving.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-014 | Not saved when off | user types what happened, turns the switch off and saves | the Predict and test is saved with no result and no answer to the prediction question |
| PA-015 | Comes back | user types what happened, turns the switch off and on again before saving | the typed text is still in the field |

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
| PA-022 | Marked done | a thought has a Predict and test, with or without a result | the Predict and test picker marks it with Done |

### Requirement: User can delete a thought's Predict and test
The Predict and test form SHALL offer Delete only for a thought that already has a Predict and test. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Predict and test, never the thought, its belief ratings or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PA-023 | Delete offered | user opens the form for a thought that has a Predict and test | a Delete action is shown |
| PA-024 | Not offered when none | user opens the form for a thought with no Predict and test | no Delete action is shown |
| PA-025 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| PA-026 | Confirmed | user confirms | the Predict and test is deleted and the form closes |
| PA-027 | Cancelled | user cancels the confirmation | the Predict and test is kept and the form stays as it was |
| PA-028 | Rest untouched | a Predict and test is deleted | the thought, its belief ratings and its other exercise records are still there |
| PA-029 | Start over | user opens the form again for that thought | the form is empty |
