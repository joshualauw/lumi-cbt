# Spec Delta

## MODIFIED Requirements

### Requirement: Daily basics card shows the selected day
Under the day panel and above the Exposures card, the Diary SHALL show a Daily basics card for the selected day. When nothing is logged, it SHALL show "Nothing logged for this day." and a "Log daily basics" button. When anything is logged, it SHALL show Sleep, Movement, and Eating as borderless tonal sub-tiles with no horizontal dividers, with pencil and trash icons at the top right, showing logged values and notes and showing unlogged items muted.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BA-001 | Card placement | user opens Diary | the Daily basics card appears below the day panel and above the Exposures card |
| BA-002 | Empty day | the selected day has no daily basics logged | the card shows Nothing logged for this day. and a Log daily basics button, with no pencil or trash icon |
| BA-003 | Full log shown | 8 December has sleep 7.5 h with note, movement Active with note, and eating Okay with note | the card shows 7.5 h, Active, Okay, each note under its item, and pencil and trash icons at the top right |
| BA-004 | Partial log mutes unlogged items | 8 December has only sleep 6.5 h logged | the card shows Sleep 6.5 h and shows Movement and Eating muted as not logged |
| BA-005 | Without a diary entry | 8 December has daily basics logged and no diary entry | the Daily basics card shows the logged basics while the day panel still says Nothing written for this day. |
| BA-006 | Another day selected | user selects 5 December on the calendar | the Daily basics card updates to show 5 December's daily basics |
| BA-007 | Note only without rating | 8 December has a movement note saved with no movement level | the card shows Movement muted as not logged alongside its note |
| BA-032 | Tonal sub-tiles without dividers | 8 December has daily basics logged | Sleep, Movement, and Eating each sit in a borderless tonal container with no horizontal Divider between them |
