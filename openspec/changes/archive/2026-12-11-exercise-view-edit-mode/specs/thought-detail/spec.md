# Spec Delta

## MODIFIED Requirements

### Requirement: A card opens the exercise for the thought
Tapping a card SHALL open that exercise's view screen for the thought, showing the thought and its saved answers read-only. Back from the view screen, and deleting the record from it, SHALL return to the thought detail. Saving an exercise from its edit screen SHALL open its view screen, and going back from there SHALL return to the thought detail.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-057 | Open view | user taps the Detective card | the Detective view screen opens for that thought with its saved clues and statement read-only |
| TD-058 | Back to the detail | user goes back from the view screen | the thought detail is shown |
| TD-059 | Delete from view | user deletes the record from the view screen and confirms | the thought detail is shown without that exercise's card, and the exercise is listed under Not yet attempted |
| TD-060 | Updated after saving | user edits and saves more of the exercise, then goes back from the view screen | the detail shows the card with the new doneness |
| TD-061 | New exercise appears | user opens an exercise from Not yet attempted, saves it, and goes back from the view screen | the Exercises section shows that exercise and Not yet attempted no longer lists it |
