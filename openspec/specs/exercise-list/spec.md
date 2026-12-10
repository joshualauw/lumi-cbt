# exercise-list Specification

## Purpose

Lets the user find an exercise in the Exercises area and go straight to the thought picker for it. What an exercise is can be read from its info icon, not in the way of the work. With no thought saved yet, the picker lets the user write the first one.

## Requirements

### Requirement: Exercises area lists exercises as cards
The Exercises area SHALL show a title bar reading Exercises, like Thoughts, with a card for each exercise below it, in the order Control check, Body feelings, Detective and Brace yourself, showing an icon, its name and a one-line description. The Detective card SHALL use a magnifying-glass icon, the Control check card a sliders icon, the Body feelings card a standing-figure icon and the Brace yourself card a shield icon. A card SHALL NOT show how many times its exercise has been used.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EL-001 | Detective card | user opens Exercises | a Detective card shows a magnifying-glass icon, the name and a one-line description |
| EL-002 | No usage count | user opens Exercises | the card shows no count of uses |
| EL-003 | Open the picker | user taps the Detective card | the thought picker for Detective opens |
| EL-010 | Title bar | user opens Exercises | a title bar reading Exercises is shown above the cards |
| EL-012 | Control check card | user opens Exercises | a Control check card shows a sliders icon, the name and a one-line description |
| EL-013 | Card order | user opens Exercises | the Control check card is above the Detective card |
| EL-014 | Open the Control check picker | user taps the Control check card | the thought picker for Control check opens |
| EL-017 | Body feelings card | user opens Exercises | a Body feelings card shows a standing-figure icon, the name and a one-line description |
| EL-019 | Open the Body feelings picker | user taps the Body feelings card | the thought picker for Body feelings opens |
| EL-022 | Brace yourself card | user opens Exercises | a Brace yourself card shows a shield icon, the name and a one-line description |
| EL-023 | Card order | user opens Exercises | the cards are in the order Control check, Body feelings, Detective, Brace yourself |
| EL-024 | Open the Brace yourself picker | user taps the Brace yourself card | the thought picker for Brace yourself opens |
| EL-027 | No Predict and test | user opens Exercises | no Predict and test card is shown |

### Requirement: A card opens its exercise's thought picker
Tapping an exercise card SHALL open the thought picker for that exercise, with no page in between, and going back from the picker SHALL return to the Exercises cards.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EL-028 | No thoughts saved | user taps an exercise card with no saved thoughts | the thought picker opens with the form to write a thought |
| EL-029 | Back to the cards | user goes back from the picker | the Exercises cards are shown again |
