# Spec Delta

## MODIFIED Requirements

### Requirement: Supplements area lists supplements as cards
The Supplements area SHALL show a title bar reading Supplements, like Thoughts, with a card for each supplement below it. Each card SHALL show an icon in a tonal circle on the left, the supplement's name, a one-line hint under it and a chevron at the right end, and tapping it SHALL open that supplement's own screen. The Coping kit card SHALL show a heart-in-hand icon, the name Coping kit and the hint "Things that help when you feel anxious".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-001 | Title bar | user opens Supplements | a title bar reading Supplements is shown above the cards |
| SL-002 | Coping kit card | user opens Supplements | a Coping kit card shows a heart-in-hand icon, the name and the hint Things that help when you feel anxious |
| SL-003 | Chevron | user opens Supplements | the card has a chevron at its right end |
| SL-005 | Open the kit | user taps the Coping kit card | the Coping kit screen opens |
