# Spec Delta

## MODIFIED Requirements

### Requirement: Thoughts area lists saved thoughts
The Thoughts area SHALL list every saved thought, newest first. Each row SHALL show the anxious thought (shortened to two lines), the thought's current belief rating, which is its most recent one, and the capture date and time. A row SHALL NOT show the situation.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-001 | Row content | a thought is saved | its row shows the anxious thought, rating and capture date and time |
| TL-002 | Newest first | two thoughts are saved at different times | the later one is listed above the earlier one |
| TL-003 | Long text | an anxious thought is longer than two lines | the row shows it cut to two lines |
| TL-004 | Latest rating | a thought has more than one belief rating | its row shows the most recent rating |
| TL-011 | Situation stays off the row | a thought is saved | its row does not show the situation, and its detail does |

### Requirement: User can open a thought
Tapping a thought's row SHALL open its detail, showing the situation, the anxious thought, the current belief rating, the capture date and time, and Edit and Delete actions.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-009 | Open detail | user taps a row | the detail shows all four fields with Edit and Delete |
| TL-010 | Back to the list | user leaves the detail | the Thoughts list is shown again |
