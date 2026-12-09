# Spec Delta

## MODIFIED Requirements

### Requirement: Exercise intro page explains the exercise and starts it
Each exercise SHALL have an intro page that says what the exercise is and what its parts are, with a Start button. The intro SHALL list the exercise's parts, numbered in order, with the same labels its doneness counts: three parts for Detective, Control check and Body feelings, and four for Predict and test. Start SHALL always be shown, whether or not any thoughts are saved, and SHALL open the thought picker for that exercise.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EL-004 | Intro content | user opens the Detective intro | it says what Detective is, names its three parts and shows Start |
| EL-005 | Start | user taps Start | the thought picker for Detective opens |
| EL-006 | Back to the cards | user leaves the intro | the Exercises cards are shown again |
| EL-011 | Start with no thoughts | user opens the Detective intro with no saved thoughts | Start is shown and opens the thought picker |
| EL-015 | Control check intro content | user opens the Control check intro | it says what Control check is, names its three parts and shows Start |
| EL-016 | Control check Start | user taps Start on the Control check intro | the thought picker for Control check opens |
| EL-020 | Body feelings intro content | user opens the Body feelings intro | it says what Body feelings is, names its three parts and shows Start |
| EL-021 | Body feelings Start | user taps Start on the Body feelings intro | the thought picker for Body feelings opens |
| EL-025 | Predict and test intro content | user opens the Predict and test intro | it says what Predict and test is, names its four parts, ending with Whether your prediction was right, and shows Start |
| EL-026 | Predict and test Start | user taps Start on the Predict and test intro | the thought picker for Predict and test opens |
