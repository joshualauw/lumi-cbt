# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Things I like about myself is listed after the Coping kit`
- TO: `### Requirement: Things I like about me is listed after the Coping kit`

## MODIFIED Requirements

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
