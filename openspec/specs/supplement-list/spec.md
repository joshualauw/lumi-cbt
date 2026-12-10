# supplement-list Specification

## Purpose

Lets the user find a supplement in the Supplements area and learn what it is before opening it, in the same way the Exercises area does for exercises.

## Requirements

### Requirement: Supplements area lists supplements as cards
The Supplements area SHALL show a title bar reading Supplements, like Thoughts and Exercises, with a card for each supplement below it. Each card SHALL show an icon in a tonal circle on the left, the supplement's name, a one-line hint under it and a chevron at the right end, in the same look as an exercise card. The Coping kit card SHALL show a heart-in-hand icon, the name Coping kit and the hint "Things that help when you feel anxious".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-001 | Title bar | user opens Supplements | a title bar reading Supplements is shown above the cards |
| SL-002 | Coping kit card | user opens Supplements | a Coping kit card shows a heart-in-hand icon, the name and the hint Things that help when you feel anxious |
| SL-003 | Chevron | user opens Supplements | the card has a chevron at its right end |
| SL-004 | Same look as exercises | user opens Supplements and then Exercises | a supplement card and an exercise card have the same layout: icon circle, name, hint, chevron |
| SL-005 | Open the intro | user taps the Coping kit card | the Coping kit intro page opens |

### Requirement: Cards are announced
Each supplement card SHALL be one button of at least 48 high, read aloud as the supplement's name followed by its hint.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-006 | Spoken card | a screen reader reaches the Coping kit card | it reads Coping kit followed by Things that help when you feel anxious |
| SL-007 | Touch target | user opens Supplements | the card is a single button at least 48 high |

### Requirement: A supplement has an intro page that is always shown
Each supplement SHALL have an intro page that says what the supplement is and what it holds, with an Open button. The intro SHALL be shown every time the user taps the supplement's card, whether or not the supplement already has content. Open SHALL open the supplement itself.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-008 | Intro content | user opens the Coping kit intro | it shows the icon, says what a coping kit is, says it holds coping methods, each a short name and what it is, and shows Open |
| SL-009 | Open | user taps Open | the Coping kit screen opens |
| SL-010 | Back to the cards | user leaves the intro | the Supplements cards are shown again |
| SL-011 | Shown again | user has coping methods and taps the Coping kit card | the intro is shown before the kit |
| SL-012 | Same look as exercise intros | user opens the Coping kit intro and an exercise intro | both use the same layout: icon circle, about text, a section, and a full-width button |

### Requirement: Things I like about me is listed after the Coping kit
The Supplements area SHALL list a second card, Things I like about me, after the Coping kit, in the same look as the Coping kit card, with a heart outline icon and the hint "Up to 10 things you like about yourself". Tapping it SHALL open its intro page, which is always shown and has an Open button leading to the Things I like about me screen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-013 | Second card | user opens Supplements | a Things I like about me card shows a heart outline icon, the name and the hint Up to 10 things you like about yourself |
| SL-014 | After the Coping kit | user opens Supplements | the Coping kit card is above the Things I like about me card |
| SL-015 | Intro | user taps the Things I like about me card | its intro page opens, titled Things I like about me, saying what it is and that it holds up to ten lines, with Open |
| SL-016 | Open | user taps Open | the Things I like about me screen opens |
| SL-017 | Intro always shown | user has written lines and taps the card | the intro is shown before the lines |
