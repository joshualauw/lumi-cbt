# supplement-list Specification

## Purpose

Lets the user find a supplement in the Supplements area and open it directly, in the same way the Exercises area opens an exercise's picker. What a supplement is can be read from its info icon.

## Requirements

### Requirement: Supplements area lists supplements as cards
The Supplements area SHALL show a title bar reading Supplements, like Thoughts, with a card for each supplement below it. Each card SHALL show an icon in a tonal circle on the left, the supplement's name, a one-line hint under it and a chevron at the right end, and tapping it SHALL open that supplement's own screen. The Coping kit card SHALL show a heart-in-hand icon, the name Coping kit and the hint "Things that help when you feel anxious".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-001 | Title bar | user opens Supplements | a title bar reading Supplements is shown above the cards |
| SL-002 | Coping kit card | user opens Supplements | a Coping kit card shows a heart-in-hand icon, the name and the hint Things that help when you feel anxious |
| SL-003 | Chevron | user opens Supplements | the card has a chevron at its right end |
| SL-005 | Open the kit | user taps the Coping kit card | the Coping kit screen opens |

### Requirement: Cards are announced
Each supplement card SHALL be one button of at least 48 high, read aloud as the supplement's name followed by its hint.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-006 | Spoken card | a screen reader reaches the Coping kit card | it reads Coping kit followed by Things that help when you feel anxious |
| SL-007 | Touch target | user opens Supplements | the card is a single button at least 48 high |

### Requirement: Knowing yourself is listed after the Coping kit
The Supplements area SHALL list a second card, Knowing yourself, after the Coping kit, in the same look as the Coping kit card, with a person outline icon and the hint "Things you know about yourself: good, neutral, and bad". Tapping it SHALL open the Knowing yourself screen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-013 | Second card | user opens Supplements | a Knowing yourself card shows a person outline icon, the name and the hint Things you know about yourself: good, neutral, and bad |
| SL-014 | After the Coping kit | user opens Supplements | the Coping kit card is above the Knowing yourself card |
| SL-015 | Open the screen | user taps the Knowing yourself card | the Knowing yourself screen opens |

### Requirement: People around me is listed after Knowing yourself
The Supplements area SHALL list a third card, People around me, after Knowing yourself, in the same look as the other supplement cards, with a group icon and the hint "People in your life and how easy it feels to talk with them". Tapping it SHALL open the People around me screen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-016 | Third card | user opens Supplements | a People around me card shows a group icon, the name and the hint People in your life and how easy it feels to talk with them |
| SL-017 | After Knowing yourself | user opens Supplements | the People around me card appears below the Knowing yourself card |
| SL-018 | Open the screen | user taps the People around me card | the People around me screen opens |

### Requirement: Assertiveness regulator is listed after People around me
The Supplements area SHALL list a fourth card, Assertiveness regulator, after People around me, in the same look as the other supplement cards, with a tune icon and the hint "Situations where you tend to be passive, assertive, or aggressive". Tapping it SHALL open the Assertiveness regulator screen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-019 | Fourth card | user opens Supplements | an Assertiveness regulator card shows a tune icon, the name, and the hint Situations where you tend to be passive, assertive, or aggressive |
| SL-020 | After People around me | user opens Supplements | the Assertiveness regulator card appears below the People around me card |
| SL-021 | Open the screen | user taps the Assertiveness regulator card | the Assertiveness regulator screen opens |

### Requirement: Positive goals is listed after Assertiveness regulator
The Supplements area SHALL list a fifth card, Positive goals, after Assertiveness regulator, in the same look as the other supplement cards, with a flag outline icon and the hint "Monthly and yearly goals you can check off". Tapping it SHALL open the Positive goals screen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SL-022 | Fifth card | user opens Supplements | a Positive goals card shows a flag outline icon, the name, and the hint Monthly and yearly goals you can check off |
| SL-023 | After Assertiveness regulator | user opens Supplements | the Positive goals card appears below the Assertiveness regulator card |
| SL-024 | Open the screen | user taps the Positive goals card | the Positive goals screen opens |
