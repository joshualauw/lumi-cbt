# Proposal

## Why

`flutter-foundation` left the Flutter app with a working shell but an empty Thoughts area. Thought capture, list, detail, edit and delete worked in the Expo app (on `dev`) and are fully specified, and every later feature (exercises, rescore) builds on a Thought. Porting them brings the Flutter app to parity, which is the point where the Flutter move can be judged and merged. Doing it now keeps the port small, before any exercise exists.

## What Changes

- Add the `thoughts` and `belief_ratings` tables (schema version 2, with a step migration from version 1), foreign keys switched on so deleting a thought removes its ratings.
- Add a thoughts DAO in `lib/db/` and Riverpod stream providers for the list and for one thought.
- Add input rules (situation and anxious thought required, spaces-only counts as empty, rating a whole number 0 to 10) and the short and full capture-date formats.
- Add the capture form and the edit form (one form, edit hides the rating) with a 0 to 10 rating slider that starts at 5.
- Replace the Thoughts placeholder with the real list: newest first, empty-state message, and a New thought button that is always visible.
- Add the thought detail with Edit and Delete, and a confirmation before delete.
- Capture, edit and detail open as full-screen routes above the bottom bar, as in the Expo app.

**Behavior is unchanged.** The existing `thought-capture` and `thought-list` specs and the `app-navigation` spec are the contract; their scenarios become the test targets. The change therefore declares `skip_specs: true`.

**Out of scope:** exercises, attempts, Rescore UI (ratings are stored as history, the only writer is capture), carrying data over from the Expo app (its database lived in Expo Go's storage and is not reachable), the Thoughts-type question from `GLOSSARY.md` Open, export and backup, E2E, dark theme, merging `experiment/flutter` into `dev` (the user's call).

Assumptions (minor, recorded rather than asked): the New thought button is a Material 3 floating action button showing only a plus icon, with the accessible name "New thought" (its tooltip); dates are fixed to English day-month order ("6 Dec", "6 December 2026") on every device, as before; timestamps are stored as epoch milliseconds, as before; no new package is needed (the slider and dialogs are in Flutter's Material library).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. No spec-level behavior changes; see `skip_specs` in `.openspec.yaml`.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | thought-data | — | Tables, schema v2 migration, thoughts DAO, input rules, date formats, Riverpod providers, data-layer tests |
| T002 | thought-form | T001 | Rating slider, capture and edit form with validation, `/thoughts/new` and `/thoughts/:id/edit` routes |
| T003 | thought-list-detail | T001, T002 | Thoughts list with empty state and New thought button, detail with delete confirmation, shell tests updated |

## Impact

- **Code:** new `lib/db/tables/`, `lib/db/daos/`, `lib/features/thoughts/{widgets,screens,providers,logic}/`; changed `lib/db/app_database.dart` (version 2, foreign keys), `lib/app/router.dart`, the Thoughts screen, and `test/app/app_shell_test.dart`. New `drift_schemas/` snapshot and generated migration helpers.
- **Dependencies:** none added.
- **Behavior:** the Thoughts area stops being a placeholder on this branch, which restores what `thought-list` already says.
- **Docs:** `GLOSSARY.md` does not change; the terms Thought, Situation, Anxious thought, Belief rating and Capture are used as defined. `ARCHITECTURE.md` may need one small update at archive: feature folders gain an optional `logic/` subfolder for pure-Dart helpers (see T001 design Decisions), since `data/` was dropped and validators and date formats need a home.
- **Git:** all work stays on `experiment/flutter`; nothing is committed unless the user asks.
