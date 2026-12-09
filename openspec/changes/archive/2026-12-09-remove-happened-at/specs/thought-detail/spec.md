# Spec Delta

## MODIFIED Requirements

### Requirement: Thought detail shows the thought and its ratings
The thought detail SHALL show the situation, the anxious thought and the date and time it was saved in a grey card, and below it a belief rating card. It SHALL NOT list every belief rating on the page; the history is opened from the card.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-001 | Thought card | user opens a thought's detail | a grey card shows its situation, anxious thought and the date and time it was saved |
| TD-005 | Back to the list | user goes back from the detail | the Thoughts list is shown |
| TD-006 | Missing thought | the detail is opened for a thought that does not exist | it closes and the Thoughts list is shown |
| TD-019 | No list of ratings | user opens the detail of a thought with several ratings | no "Belief ratings" title and no card for each rating are shown on the page |
