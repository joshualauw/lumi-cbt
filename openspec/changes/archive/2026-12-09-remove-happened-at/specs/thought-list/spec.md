# Spec Delta

## MODIFIED Requirements

### Requirement: Thoughts area lists saved thoughts
The Thoughts area SHALL list every saved thought, newest first by when it was saved. Each row SHALL show the situation and the anxious thought in full, its belief rating (see "Card shows how the belief rating changed") and the date and time it was saved, aligned to the right edge of the card on its bottom line. The situation SHALL be shown above the anxious thought, quieter and smaller than it. The rating SHALL be plain text with no icon and no "/10", in the same text size as the anxious thought.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-001 | Row content | a thought is saved | its row shows the situation, anxious thought, belief rating and the date and time it was saved |
| TL-002 | Newest first | two thoughts were saved at different times | the one saved later is listed above the other |
| TL-004 | Latest rating | a thought has more than one belief rating | its row ends its rating with the most recent rating |
| TL-012 | Situation above the thought | a thought is saved | its row shows the situation above the anxious thought, in a quieter style and a smaller size than the thought |
| TL-013 | Long text in full | the situation and the anxious thought are each longer than two lines | the row shows both completely, with nothing cut off |
| TL-014 | Rating look | a thought is saved | its rating is shown without an icon and without "/10", in the same text size as the anxious thought |
| TL-045 | Date on the right | a thought is saved | its date and time is on the card's bottom line, against the right edge of the card |
| TL-046 | Date format | a thought is saved on 6 December 2026 at 14:30 | its row shows 06/12/2026 14:30 |

### Requirement: List order ignores priority
The Thoughts area SHALL keep listing thoughts newest first by when they were saved, whatever their priority. It SHALL NOT offer sorting or filtering by priority.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-043 | Order unchanged | a thought with priority Low was saved later than one with priority High | the Low thought is listed above the High one |
| TL-044 | No priority controls | user opens the Thoughts area | no sort or filter by priority is offered |
