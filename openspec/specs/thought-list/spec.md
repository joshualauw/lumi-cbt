# thought-list Specification

## Purpose

Shows the user their saved thoughts in the Thoughts area, newest first, and lets them start a new capture or open any thought.

## Requirements

### Requirement: Thoughts area lists saved thoughts
The Thoughts area SHALL list every saved thought, newest first. Each row SHALL show the situation (one line, quieter than the thought), the anxious thought (shortened to two lines), the thought's current belief rating, which is its most recent one, and the capture date and time. The situation SHALL be shown above the anxious thought.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-001 | Row content | a thought is saved | its row shows the situation, anxious thought, rating and capture date and time |
| TL-002 | Newest first | two thoughts are saved at different times | the later one is listed above the earlier one |
| TL-003 | Long text | an anxious thought is longer than two lines | the row shows it cut to two lines |
| TL-004 | Latest rating | a thought has more than one belief rating | its row shows the most recent rating |
| TL-012 | Situation above the thought | a thought is saved | its row shows the situation above the anxious thought, in a quieter style and a smaller size than the thought |

### Requirement: Empty Thoughts area invites a first capture
When no thoughts are saved, the Thoughts area SHALL show a short message and a button to capture a thought.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-005 | Nothing saved yet | user opens Thoughts with no saved thoughts | the message and the New thought button are shown |
| TL-006 | First thought saved | user saves their first thought | the list replaces the message |

### Requirement: New thought button is always available
The Thoughts area SHALL show a New thought button whether or not any thoughts are saved. Tapping it SHALL open the capture form.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-007 | Button with thoughts | user taps New thought on a list with thoughts | the capture form opens |
| TL-008 | Button when empty | user taps New thought on an empty list | the capture form opens |

### Requirement: User can open a thought
Tapping a thought's row SHALL open its detail, showing the situation, the anxious thought, the current belief rating, the capture date and time, and Edit and Delete actions.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-009 | Open detail | user taps a row | the detail shows all four fields with Edit and Delete |
| TL-010 | Back to the list | user leaves the detail | the Thoughts list is shown again |
