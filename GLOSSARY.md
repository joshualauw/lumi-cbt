# Glossary

> Domain language for this project. Technology lives in `ARCHITECTURE.md`; behavior in specs.

## Purpose

Lumi is a personal app for one person doing CBT homework under a therapist's guidance. The user captures their anxious thoughts, then works the same thoughts through several exercises to test and rebalance them, and rescores how much they believe each one.

## Why

The therapist asked the user to finish a printed CBT workbook, which the user finds boring and childish. Lumi replaces pen and paper with a less clunky digital version the user designs themselves, so the work gets done and can be shown to the therapist before treatment ends (deadline: next month). Source material: *CBT Toolbox for Children & Adolescents* (Phifer, Crowder, Elsenraat, Hull; PESI, 2017), **borrowed from, not copied** (fidelity to be decided as the work goes on).

## Users

| User | Who they are | Goal |
|---|---|---|
| Me (the user) | The builder and only primary user, in therapy for anxiety and depression | Finish the homework in a form they can stand, and show it to the therapist |
| Therapist | Guides the user's treatment; sees the finished app | Confirm the user did the work and see how it went |

Not for: children (despite the book's audience), caregivers, other clients. Others "probably" later: see Open.

## Features

| Feature | For | Lets them |
|---|---|---|
| Thought capture | Me | Record a thought: its situation, the anxious thought and a starting belief rating (0–10) |
| Exercises | Me | Run any saved thought through borrowed book exercises, any number of times (thoughts × exercises) |
| Rescore | Me | Go back to a thought after attempts and set a new belief rating |

Starter exercises (v1 candidates, `Inferred` from the user's list):

| Exercise | What it asks |
|---|---|
| Control check | Is this thought about something in my control or not? |
| Hierarchy ranking | Rank the thought against others by how strong or important it is |
| Body feelings | Describe what the thought feels like in the body |
| Fact check | What makes it feel true vs not true; write a more balanced thought |
| Predict and test | Plan a test, predict the outcome, then record the actual outcome |

Out of scope: most of the book's 200+ worksheets, its other clinical areas (Trauma, ADHD, Autism, Conduct Disorder), the Caregiver Worksheets, and the book's art-based activities.

## Terms

| Term | Meaning | Avoid | Related |
|---|---|---|---|
| Anxious thought | The part of a thought that says what the user expects will happen. | negative thought, belief | Situation, Thought |
| Attempt | One run of one exercise on one thought, with its answers. A thought can have many attempts. | session, try | Exercise, Thought |
| Belief rating | How strongly the user believes the anxious thought right now, from 0 to 10. Set at capture and changed by Rescore. | score (alone), confidence | Rescore |
| Capture | Recording a new thought. | log, add | Thought |
| Exercise | A reusable activity borrowed from the book that works on a thought (e.g. Fact check). | worksheet, activity | Attempt |
| Rescore | Setting a new belief rating on a thought after attempts. The old rating stays as history. `Decided by Claude` | reassess, re-rate | Belief rating |
| Situation | What was happening when the anxious thought came up. | trigger, context | Thought |
| Thought | The unit Lumi tracks: a situation, an anxious thought and a belief rating. | entry, worry | Capture, Attempt |

## Open

| Question | Owner |
|---|---|
| Will the therapist or other people use the app, and what can they see? | User |
| Depression thoughts are not always predictions ("what will happen"). Does Thought need a looser form, or a type? | User |
| Which of the five starter exercises ship in v1, and in what order? | User |
| Is "challenge" a word to keep for the whole process, or is Attempt enough? | User |
| How closely should exercises follow the book's wording? | User |
| Should Rescore keep history of all ratings (assumed yes)? | User |
