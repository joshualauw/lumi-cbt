# exercise-list Specification

## Purpose

Lets the user find an exercise in the Exercises area and learn what it is before starting it. It also invites a first capture when there is no thought to work on.

## Requirements

### Requirement: Exercises area lists exercises as cards
The Exercises area SHALL show a title bar reading Exercises, like Thoughts, with a card for each exercise below it, in the order Control check, Body feelings, Detective and Brace yourself, showing an icon, its name and a one-line description. The Detective card SHALL use a magnifying-glass icon, the Control check card a sliders icon, the Body feelings card a standing-figure icon and the Brace yourself card a shield icon. A card SHALL NOT show how many times its exercise has been used.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EL-001 | Detective card | user opens Exercises | a Detective card shows a magnifying-glass icon, the name and a one-line description |
| EL-002 | No usage count | user opens Exercises | the card shows no count of uses |
| EL-003 | Open the intro | user taps the Detective card | the Detective intro page opens |
| EL-010 | Title bar | user opens Exercises | a title bar reading Exercises is shown above the cards |
| EL-012 | Control check card | user opens Exercises | a Control check card shows a sliders icon, the name and a one-line description |
| EL-013 | Card order | user opens Exercises | the Control check card is above the Detective card |
| EL-014 | Open the Control check intro | user taps the Control check card | the Control check intro page opens |
| EL-017 | Body feelings card | user opens Exercises | a Body feelings card shows a standing-figure icon, the name and a one-line description |
| EL-019 | Open the Body feelings intro | user taps the Body feelings card | the Body feelings intro page opens |
| EL-022 | Brace yourself card | user opens Exercises | a Brace yourself card shows a shield icon, the name and a one-line description |
| EL-023 | Card order | user opens Exercises | the cards are in the order Control check, Body feelings, Detective, Brace yourself |
| EL-024 | Open the Brace yourself intro | user taps the Brace yourself card | the Brace yourself intro page opens |
| EL-027 | No Predict and test | user opens Exercises | no Predict and test card is shown |

### Requirement: Exercise intro page explains the exercise and starts it
Each exercise SHALL have an intro page that says what the exercise is and what its parts are, with a Start button. The intro SHALL list the exercise's parts, numbered in order, with the same labels its doneness counts: three parts for Detective, Control check and Body feelings, and four for Brace yourself. Start SHALL always be shown, whether or not any thoughts are saved, and SHALL open the thought picker for that exercise.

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
| EL-025 | Brace yourself intro content | user opens the Brace yourself intro | it says what Brace yourself is, names its four parts, ending with What is most likely, and shows Start |
| EL-026 | Brace yourself Start | user taps Start on the Brace yourself intro | the thought picker for Brace yourself opens |
