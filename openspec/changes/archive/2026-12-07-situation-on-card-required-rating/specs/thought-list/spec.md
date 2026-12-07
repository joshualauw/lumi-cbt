# Spec Delta

## MODIFIED Requirements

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
