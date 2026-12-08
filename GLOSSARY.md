# Glossary

> Domain language for this project. Technology lives in `ARCHITECTURE.md`; behavior in specs.

## Purpose

Lumi is a personal app for one person doing CBT homework under a therapist's guidance. The user captures their anxious thoughts, then works the same thoughts through several exercises to test and rebalance them, and rescores how much they believe each one. Alongside, they keep standalone supplements that are not about any thought.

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
| Thought capture | Me | Record a thought: its situation, the anxious thought, when it happened, a starting belief rating (0–10) and a priority (low, medium or high) |
| Exercises | Me | Run any saved thought through borrowed book exercises, once per exercise; the answers stay as one record the user edits over time |
| Supplements | Me | Fill in standalone activities borrowed from the book, kept as their own living records and never tied to thoughts |
| Rescore | Me | Go back to a thought after exercises and set a new belief rating |

Starter exercises (all four built, in the order the app lists them):

| Exercise | What it asks |
|---|---|
| Control check | Is this thought about something in my control: in my control, partly, or outside my control? Why? And, only when part of it is not in my control, what could help me let go of that part (optional) |
| Body feelings | Which places in the body do I feel this thought (head, throat, chest, stomach, hands, legs, all over), what does it feel like at each one in my own words (optional), and how strong is it overall: mild, medium or strong (optional) |
| Detective | Clues that make the thought feel true, clues that disprove it, and a realistic thought or self-statement (required) |
| Predict and test | What could I do to test this thought (required), what do I think will happen (required), and, once I say I tested it, what actually happened (required) and whether my prediction was right: as predicted, partly or not as predicted (optional) |

Starter supplements (v1 candidates, `Inferred` from the user's list):

| Supplement | What it holds |
|---|---|
| Coping kit | The user's personal set of things that help when anxious |
| 25 things I like about myself | A list of 25 positive things about themselves |

Out of scope: most of the book's 200+ worksheets (as exercises or supplements), its other clinical areas (Trauma, ADHD, Autism, Conduct Disorder), and the Caregiver Worksheets.

## Terms

| Term | Meaning | Avoid | Related |
|---|---|---|---|
| Anxious thought | The part of a thought that says what the user expects will happen. | negative thought, belief | Situation, Thought |
| Belief rating | How strongly the user believes the anxious thought right now, from 0 to 10. Set at capture and changed by Rescore. | score (alone), confidence | Rescore, Priority |
| Capture | Recording a new thought. | log, add | Thought |
| Exercise | A reusable activity borrowed from the book that works on a thought (e.g. Detective). Any exercise can be run on any thought, once; the answers stay as one record the user edits in place, with no history of past runs. | worksheet, activity, attempt, challenge | Thought, Supplement |
| Happened at | The date and time the situation happened, as the user says. It starts at the moment of capture, can be changed to any earlier moment, and is never later than now. It is the date Lumi shows and sorts thoughts by. | date (alone), created at, captured at | Thought, Capture |
| Priority | How much attention the user thinks a thought deserves: low, medium or high. Set at capture and edited in place; no history. | hierarchy, rank, importance | Thought, Belief rating |
| Rescore | Setting a new belief rating on a thought after exercises. Earlier ratings stay as history, shown on the thought. | reassess, re-rate | Belief rating |
| Situation | What was happening when the anxious thought came up. | trigger, context | Thought |
| Supplement | A standalone activity borrowed from the book (e.g. Coping kit). One living record the user edits over time; not run on thoughts. | extra, worksheet | Exercise |
| Thought | The unit Lumi tracks: a situation, an anxious thought, when it happened, a belief rating and a priority. | entry, worry | Capture, Exercise, Happened at, Priority |

## Open

| Question | Owner |
|---|---|
| Will the therapist or other people use the app, and what can they see? | User |
| Depression thoughts are not always predictions ("what will happen"). Does Thought need a looser form, or a type? | User |
| Which supplements ship in v1, and in what order? | User |
| How closely should exercises follow the book's wording? | User |
