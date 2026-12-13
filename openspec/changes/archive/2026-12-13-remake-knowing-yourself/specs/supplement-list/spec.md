# Spec Delta

## RENAMED Requirements

- FROM: ### Requirement: Things I like about me is listed after the Coping kit
  TO: ### Requirement: Knowing yourself is listed after the Coping kit

- FROM: ### Requirement: People around me is listed after Things I like about me
  TO: ### Requirement: People around me is listed after Knowing yourself

## MODIFIED Requirements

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
