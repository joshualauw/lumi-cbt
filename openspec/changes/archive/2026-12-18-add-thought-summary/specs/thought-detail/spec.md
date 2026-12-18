# Spec Delta

## MODIFIED Requirements

### Requirement: Thought detail shows the thought and its ratings
The thought detail SHALL show the situation, the anxious thought and the date and time it was saved in a grey card, and below it a belief rating card. It SHALL NOT list every belief rating on the page; the history is seen in Summary, reached from the card.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-001 | Thought card | user opens a thought's detail | a grey card shows its situation, anxious thought and the date and time it was saved |
| TD-005 | Back to the list | user goes back from the detail | the Thoughts list is shown |
| TD-006 | Missing thought | the detail is opened for a thought that does not exist | it closes and the Thoughts list is shown |
| TD-019 | No list of ratings | user opens the detail of a thought with several ratings | no "Belief ratings" title and no card for each rating are shown on the page |

## ADDED Requirements

### Requirement: View history opens Summary on the thought
View history SHALL open the Summary area with Thoughts selected, this thought chosen and the current month shown, whatever Summary showed before. It SHALL NOT open a sheet.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TD-084 | Opens Summary on the thought | user taps View history on a thought's detail | Summary is shown with Thoughts selected, that thought chosen and the current month shown |
| TD-085 | Overrides what Summary showed | Summary was left on Mood in October with another thought chosen and user taps View history | Summary shows Thoughts, this thought and the current month |
| TD-086 | No sheet | user taps View history | no sheet is shown and no list of ratings with dates is opened |
| TD-087 | Summary marked selected | user taps View history | the bottom bar marks Summary as selected |
| TD-088 | Shows the new rating | user rescores a thought and taps View history | the Belief heatmap's cell for today holds the new rating |

## REMOVED Requirements

### Requirement: View history opens a timeline of the ratings
**Reason**: The month Belief heatmap and the Belief rating card in Summary replace the all-time timeline sheet; the user cares about recent months, not all-time history.
**Migration**: View history now opens Summary on the thought and the current month; older months are reached with the Month chooser. Scenario codes TD-026 to TD-032 and TD-039 are retired and not reused.
