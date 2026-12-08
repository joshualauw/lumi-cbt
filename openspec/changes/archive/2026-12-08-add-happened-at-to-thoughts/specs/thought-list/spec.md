# Spec Delta

## MODIFIED Requirements

### Requirement: Thoughts area lists saved thoughts
The Thoughts area SHALL list every saved thought, newest first by when it happened. Each row SHALL show the situation and the anxious thought in full, with no cut-off, the thought's current belief rating, which is its most recent one, and the date and time it happened. The row SHALL NOT show when the thought was saved. The situation SHALL be shown above the anxious thought, quieter and smaller than it. The rating SHALL be plain text with no icon, in the same text size as the anxious thought.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-001 | Row content | a thought is saved | its row shows the situation, anxious thought, rating and the date and time it happened |
| TL-002 | Newest first | two thoughts happened at different times | the one that happened later is listed above the other |
| TL-004 | Latest rating | a thought has more than one belief rating | its row shows the most recent rating |
| TL-012 | Situation above the thought | a thought is saved | its row shows the situation above the anxious thought, in a quieter style and a smaller size than the thought |
| TL-013 | Long text in full | the situation and the anxious thought are each longer than two lines | the row shows both completely, with nothing cut off |
| TL-014 | Rating look | a thought is saved | its rating is shown without an icon, in the same text size as the anxious thought |
| TL-022 | Backdated thought | a thought is saved today with a date and time earlier than another saved thought's | it is listed below that thought, and its row shows the earlier date and time |
| TL-023 | Save time not shown | a thought is saved with a date and time earlier than now | its row shows that date and time and not the time it was saved |
