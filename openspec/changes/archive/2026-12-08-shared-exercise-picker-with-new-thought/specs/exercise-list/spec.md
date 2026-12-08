# Spec Delta

## MODIFIED Requirements

### Requirement: Exercise intro page explains the exercise and starts it
Each exercise SHALL have an intro page that says what the exercise is and what its parts are, with a Start button. Detective's intro SHALL name its three parts. Start SHALL always be shown, whether or not any thoughts are saved, and SHALL open the thought picker for that exercise.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EL-004 | Intro content | user opens the Detective intro | it says what Detective is, names its three parts and shows Start |
| EL-005 | Start | user taps Start | the thought picker for Detective opens |
| EL-006 | Back to the cards | user leaves the intro | the Exercises cards are shown again |
| EL-011 | Start with no thoughts | user opens the Detective intro with no saved thoughts | Start is shown and opens the thought picker |

## REMOVED Requirements

### Requirement: Intro invites a first capture when no thoughts exist
**Reason**: The thought picker now lets the user create a thought on the spot, so the intro no longer sends them to the capture form first.
**Migration**: With no thoughts, Start opens the picker with the new-thought form already open (see `exercise-thought-picker`, ET-014); EL-007 to EL-009 no longer apply.
