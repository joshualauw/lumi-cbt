# supplement-list Specification

## Purpose

Lets the user find a supplement in the Supplements area and open it directly, in the same way the Exercises area opens an exercise's picker. What a supplement is can be read from its info icon.

## Requirements

### Requirement: Supplements area lists supplements as cards
The Supplements area SHALL show a title bar reading Supplements, like Thoughts and Exercises, with a card for each supplement below it. Each card SHALL show an icon in a tonal circle on the left, the supplement's name, a one-line hint under it and a chevron at the right end, in the same look as an exercise card, and tapping it SHALL open that supplement's own screen. The Coping kit card SHALL show a heart-in-hand icon, the name Coping kit and the hint "Things that help when you feel anxious".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-001 | Title bar | user opens Supplements | a title bar reading Supplements is shown above the cards |
| SL-002 | Coping kit card | user opens Supplements | a Coping kit card shows a heart-in-hand icon, the name and the hint Things that help when you feel anxious |
| SL-003 | Chevron | user opens Supplements | the card has a chevron at its right end |
| SL-004 | Same look as exercises | user opens Supplements and then Exercises | a supplement card and an exercise card have the same layout: icon circle, name, hint, chevron |
| SL-005 | Open the kit | user taps the Coping kit card | the Coping kit screen opens |

### Requirement: Cards are announced
Each supplement card SHALL be one button of at least 48 high, read aloud as the supplement's name followed by its hint.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-006 | Spoken card | a screen reader reaches the Coping kit card | it reads Coping kit followed by Things that help when you feel anxious |
| SL-007 | Touch target | user opens Supplements | the card is a single button at least 48 high |

### Requirement: Things I like about me is listed after the Coping kit
The Supplements area SHALL list a second card, Things I like about me, after the Coping kit, in the same look as the Coping kit card, with a heart outline icon and the hint "Up to 10 things you like about yourself". Tapping it SHALL open the Things I like about me screen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-013 | Second card | user opens Supplements | a Things I like about me card shows a heart outline icon, the name and the hint Up to 10 things you like about yourself |
| SL-014 | After the Coping kit | user opens Supplements | the Coping kit card is above the Things I like about me card |
| SL-015 | Open the screen | user taps the Things I like about me card | the Things I like about me screen opens |
