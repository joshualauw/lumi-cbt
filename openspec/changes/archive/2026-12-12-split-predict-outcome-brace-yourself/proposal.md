# Proposal

## Why

Currently, **Brace yourself** mixes two distinct CBT steps in one form: predicting outcomes (worst, best, most likely) and planning what to do. Splitting outcome prediction into its own **Predict the outcome** exercise and expanding **Brace yourself** with **Possible solutions** (and each solution's **Pros** and **Cons**, adapted from *Finding Another Solution* in *CBT Toolbox for Children & Adolescents*) makes each exercise clearer and closer to its therapeutic purpose, while migrating existing records cleanly.

## What Changes

- **Add `Predict the outcome` exercise**:
  - Give it its own key (`predict_outcome`), slug (`predict-the-outcome`), title (`Predict the outcome`), and eye/outlook icon (`Icons.visibility_outlined`).
  - Keep the three outcome questions in the existing order: `"What is the worst thing that could happen?"`, `"What is the best thing that could happen?"`, and `"What is most likely to happen?"` (removing `"What will you do if you are forced into this situation again?"`).
  - Count 3 named parts for doneness (`The worst that could happen`, `The best that could happen`, `What is most likely`).
- **Update `Brace yourself` exercise**:
  - Keep the title `Brace yourself`, shield icon (`Icons.shield_outlined`), key (`brace_yourself`), and the opening question `"What will you do if you are forced into this situation again?"` (with its hint `"Something small you could do or tell yourself."`).
  - Remove the three outcome questions (now in `Predict the outcome`).
  - **BREAKING** (for the `Brace yourself` form/record shape): replace the outcome fields with a dynamic **Possible solutions** list where each solution card captures the solution text, its **Pros**, and its **Cons**, with add/remove controls matching existing list fields.
  - Count 2 named parts for doneness (`What you will do`, `Possible solutions`).
- **Update `Thought detail` order and counts**:
  - Show five exercises in canonical order: `Control check`, `Body feelings`, `Detective`, `Predict the outcome`, `Brace yourself` (and `Not yet attempted (5)` when none are saved).
- **Migrate existing `brace_yourself` data and legacy backups**:
  - Bump Drift `schemaVersion` from 12 to 13 (`from12To13`): split each existing `brace_yourself` row so `worst`/`best`/`likely` move to `predict_outcome` (when any of the three has text, or when all four legacy fields are empty) and `action` stays on `brace_yourself` (with `solutions: []`) when `action` has text (otherwise remove the empty `brace_yourself` row).
  - Apply the same split during Backup import when reading a legacy `brace_yourself` record that carries `worst`/`best`/`likely` and no `solutions` field.

## Capabilities

### New Capabilities

- `predict-the-outcome-exercise`: per-thought exercise for writing the worst, best, and most likely things that could happen, with read-only view, edit-in-place, and delete confirmation.

### Modified Capabilities

- `brace-yourself-exercise`: replace the three outcome questions with a dynamic list of possible solutions (each with pros and cons) below `"What will you do if you are forced into this situation again?"`.
- `exercise-doneness`: add `Predict the outcome` (3 parts) and update `Brace yourself` (2 parts: `What you will do`, `Possible solutions`).
- `thought-detail`: list five exercises in canonical order (`Control check`, `Body feelings`, `Detective`, `Predict the outcome`, `Brace yourself`), update empty `Not yet attempted (5)` count, and show the `Predict the outcome` icon alongside the `Brace yourself` shield icon.
- `intro-sheet`: include `Predict the outcome` alongside `Brace yourself` for edit/view app bar info icons and intro sheets.
- `data-backup`: split legacy `brace_yourself` records on import into `predict_outcome` and `brace_yourself` without altering `formatVersion`.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | predict-the-outcome-and-migration | — | Add `Predict the outcome` (`predict_outcome`), 3-part doneness, form/view screens, catalog registration, Drift v12→v13 migration, and legacy backup import split |
| T002 | brace-yourself-solutions | T001 | Update `Brace yourself` answers, 2-part doneness, form/view screens with `Possible solutions` (Pros & Cons), and update/add tests |

## Impact

- **Users and features** (`GLOSSARY.md`): Me and Therapist; updates the `Exercises` table in `GLOSSARY.md`: adds `Predict the outcome` (worst, best, and most likely outcome) and updates `Brace yourself` (what you will do if forced into the situation again, plus possible solutions with their pros and cons). No new `Terms` entry needed.
- **Out of scope**: auto-selecting a winning solution, rating/scoring solutions, or touching `predict_and_test` (already retired).
- **Code**: `lib/db/` (`app_database.dart`, `app_database.steps.dart`, `drift_schemas/`), `lib/features/exercises/` (`logic/exercise_keys.dart`, `logic/predict_outcome_answers.dart`, `logic/brace_yourself_answers.dart`, `logic/doneness/`, `providers/exercise_providers.dart`, `widgets/exercise_catalog.dart`, `widgets/solution_list_field.dart`, `screens/predict_outcome_*.dart`, `screens/brace_yourself_*.dart`), `lib/features/settings/logic/backup_codec.dart`, and matching unit/widget/migration tests in `test/`.
- **Data**: Drift schema v13 migration splits existing `brace_yourself` records in `exercise_records`; Backup `formatVersion` stays `1` while legacy `brace_yourself` payloads are split on import.
- **UI**: yes (`mockup.html` covers `Predict the outcome` form & view, updated `Brace yourself` form & view with possible solutions + pros/cons, and `Thought detail` exercise order/icons in Light and Dark themes).
