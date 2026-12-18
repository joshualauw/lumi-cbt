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
| Thought capture | Me | Record a thought: its situation, the anxious thought, a starting belief rating (1–10) and a priority (low, medium or high) |
| Exercises | Me | Run any saved thought through exercises from the thought's detail screen, most borrowed from the book, once per exercise. Save at any stage, even half filled; the answers stay as one record the user edits over time, and the thought detail shows its doneness |
| Supplements | Me | Fill in standalone activities borrowed from the book, kept as their own living records and never tied to thoughts |
| Diary | Me | Record one entry per day: a mood (0–5, shown as an emoji) and optional text, plus optional Daily basics (sleep, movement, eating and notes), for any day up to today. Entries are viewed on a month calendar with the selected day shown below it |
| Exposures | Me | From the Diary, record that they faced a thought on a day, with a score from 0 to 10 and an optional note, open each exposure on its own detail screen from the Diary or Thought detail, and compare it against each attempted exercise on that thought |
| Rescore | Me | Go back to a thought after exercises and set a new belief rating |
| Summary | Me, Therapist | Review visual summaries of Lumi records: monthly Mood and Daily basics counts, averages, and trend, plus per-thought monthly Belief and Exposure heatmaps, bucketed counts, and averages |
| Settings | Me | Keep app-level choices that are not about a thought. First section is Interface (Theme); second is Notification (Diary reminder); third is Storage: export a Backup, import one (replaces everything) or delete everything; fourth is About (app version and book attribution) |

Exercises:

| Exercise | What it asks |
|---|---|
| Control check | Is this thought about something in my control: in my control, partly, or outside my control? Why? And what could help me let go of the part that is not in my control (only when it is not fully in my control) |
| Body feelings | Which places in the body do I feel this thought (head, throat, chest, stomach, hands, legs, all over), what does it feel like at each one in my own words, and how strong is it overall: mild, medium or strong |
| Detective | Clues that make the thought feel true, clues that disprove it, and a realistic thought or self-statement |
| Predict the outcome | What is the worst thing that could happen, the best thing that could happen, and what is most likely |
| Brace yourself | What will I do if I am forced into this situation again, and possible solutions with their pros and cons |

Supplements:

| Supplement | What it holds |
|---|---|
| Coping kit | A list of the user's coping methods, the things that help when they feel anxious |
| Knowing yourself | Unlimited lists of things the user knows about themselves grouped as Good, Neutral, and Bad, read back on a view screen and changed on a separate edit screen |
| People around me | People in the user's life grouped by Family, Friends, Work, Community, or Others, each with a 1–5 comfort level (higher = more comfortable) and optional notes |
| Assertiveness regulator | Unlimited lists of situations where the user tends to be passive, assertive, or aggressive, read back on a view screen and changed on a separate edit screen |
| Positive goals | Monthly and yearly checklists of positive goals the user sets, steps through by month or year, and checks off |

Out of scope: most of the book's 200+ worksheets (as exercises or supplements), its other clinical areas (Trauma, ADHD, Autism, Conduct Disorder), and the Caregiver Worksheets.

## Terms

| Term | Meaning | Avoid | Related |
|---|---|---|---|
| Anxious thought | The part of a thought that says what the user expects will happen. | negative thought, belief | Situation, Thought |
| Backup | The complete JSON file that restores everything on the phone: every thought, belief rating, exercise record, supplement, diary entry, exposure, exercise comparison and daily basics log. Not the readable file for the therapist, which is deferred. | snapshot, dump | Export, Import |
| Belief rating | How strongly the user believes the anxious thought right now, from 1 to 10 (1–4 Comfortable, 5–7 Manageable, 8–10 Unapproachable). Set at capture and changed by Rescore. | score (alone), confidence | Rescore, Priority |
| Capture | Recording a new thought. | log, add | Thought |
| Coping method | A short name for something that helps when the user feels anxious, with details of what it is. Kept in the Coping kit and not tied to a thought. | coping skill, technique | Coping kit, Supplement |
| Created at | When the thought was saved. It is set once, at capture, and never changed, not by editing and not by Rescore. It is the date Lumi shows and sorts thoughts by. | date (alone), happened at, captured at | Thought, Capture |
| Daily basics | One day's optional sleep (tracked via Diary Sleep timer or bedtime/wake-up times), movement (None, Light, Active), and eating (Bad, Okay, Good), each with an optional note. At most one per local date; can be saved partially, edited, or deleted. | habits, exercise (for movement), food log | Diary entry, Mood |
| Delete everything | Removing every thought, belief rating, exercise record, supplement, diary entry, exposure, exercise comparison and daily basics log from the phone in one step, after the user confirms. | reset, wipe, clear | Backup |
| Diary entry | One day's mood and optional text. At most one per day, kept by the phone's local date; the user can edit or delete it. | journal, log, note | Mood |
| Doneness | How far along a saved exercise is: how many of its named parts have something written, out of the parts that apply, shown as m/n (for example 3/4 done). A part that does not apply counts in neither number. An exercise with no record has no doneness. Worked out from the saved answers, never stored. | progress, completion, score | Exercise, Thought |
| Exercise | A reusable activity, usually borrowed from the book, that works on a thought (e.g. Detective). Any exercise can be run on any thought, once; nothing is required to save it, so it can be saved at any stage. The answers stay as one record the user edits in place, with no history of past runs. | worksheet, activity, attempt, challenge | Doneness, Thought, Supplement |
| Exercise comparison | A reflection ("How it compared") saved on one exposure comparing what actually happened against one attempted exercise of the parent thought. At most one per exposure and exercise; edited and saved directly. | actual vs reality, review | Exposure, Exercise, Thought |
| Exposure | One day on which the user faced a thought, with a score from 0 to 10 for how it went (10 is great) and an optional note. At most one per thought per day; the user can edit or delete it. Not a belief rating. | challenge, attempt, practice | Thought, Diary entry |
| Export | Saving a Backup file to a place the user chooses. Nothing stored changes. | download | Backup, Import |
| Import | Loading a Backup file. It replaces everything on the phone and never merges; a bad file changes nothing. | restore (alone), merge | Backup, Export |
| Mood | How the day felt, on six steps from 0 to 5, shown as an emoji from a sad face to a happy face and never as a number on Diary entries; Summary may display a monthly 0–5 average and 0–5 trend position. Not a belief rating. | feeling score, rating | Diary entry, Belief rating, Summary |
| Priority | How much attention the user thinks a thought deserves: low, medium or high. Set at capture and edited in place; no history. | hierarchy, rank, importance | Thought, Belief rating |
| Rescore | Setting a new belief rating on a thought after exercises. Earlier ratings stay as history, shown in Summary. | reassess, re-rate | Belief rating, Summary |
| Situation | What was happening, or the kind of situation, when the anxious thought came up. | trigger, context | Thought |
| Summary | A top-level area showing visual summaries of Lumi records for Mood (with Daily basics) and Thoughts (per-thought monthly heatmaps and bucketed counts and averages of Belief ratings and Exposure scores). | analytics, dashboard, reports | Mood, Daily basics, Belief rating, Exposure |
| Supplement | A standalone activity borrowed from the book (e.g. Coping kit). One living record the user edits over time; not run on thoughts. | extra, worksheet | Exercise |
| Theme | The app's look: System default (follows the phone), Light or Dark. A preference of this phone, kept out of the Backup and untouched by Delete everything. | dark mode (as the setting name), appearance | Backup, Delete everything |
| Thought | The unit Lumi tracks: a situation, an anxious thought, a belief rating and a priority, with the time it was saved. | entry, worry | Capture, Created at, Exercise, Exposure, Priority |

## Open

| Question | Owner |
|---|---|
| Will the therapist or other people use the app, and what can they see? | User |
| Depression thoughts are not always predictions ("what will happen"). Does Thought need a looser form, or a type? | User |
| Which supplements ship in v1, and in what order? | User |
| How closely should exercises follow the book's wording? | User |
