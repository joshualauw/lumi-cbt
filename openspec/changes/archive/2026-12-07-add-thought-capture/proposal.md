# Proposal

## Why

Every other feature (exercises, attempts, rescoring) works on a thought, and today the Thoughts area is an empty placeholder. Recording thoughts is the first real feature and the first use of the database, so it also fixes the data-access and form conventions the rest will follow. The therapist deadline is next month, so the first slice has to be small and end-to-end.

## What Changes

- The user can capture a thought: a situation, an anxious thought, and a belief rating from 0 to 10.
- The Thoughts area lists saved thoughts, newest first, with an empty state and a "New thought" button.
- A thought opens in a detail view. Its situation and anxious-thought text can be edited, and it can be deleted after a confirmation.
- The belief rating is stored in its own history table. The capture rating is the first row. No Rescore UI is built here, and the rating cannot be edited directly.
- Thought has one shape: no type field. For this user anxiety and depression overlap, so a split would never be used.
- The Thoughts area stops being a placeholder (**BREAKING** for the `app-navigation` placeholder scenario for Thoughts).

Assumptions (minor, recorded rather than asked): situation and anxious thought are required; the rating is set with a slider that starts at 5, so it is always set; text length is not limited; saving a new thought returns to the list.

## Capabilities

### New Capabilities
- `thought-capture`: record a thought, edit its text, delete it with confirmation.
- `thought-list`: list thoughts, empty state, start a capture, open a thought's detail.

### Modified Capabilities
- `app-navigation`: only the Exercises area remains a placeholder; the Thoughts placeholder scenario is retired.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | thought-data | — | Thoughts and belief ratings tables, migration, data access, data-layer tests |
| T002 | thought-form | T001 | Capture and edit form with validation and the 0-10 rating slider |
| T003 | thought-list-detail | T001, T002 | List with empty state, detail view, delete, Thoughts area wired up |

## Impact

- New: `thoughts` and `belief_ratings` tables and a migration; `thoughts` feature code; routes under `src/app/thoughts/`.
- Changed: `src/db/client.ts` (foreign keys on), a new `DatabaseProvider` in `src/db/`, the Thoughts screen, the root layout, one navigation test (AN-007 retired).
- New dependencies: `zod` (form validation), `@react-native-community/slider` (rating slider, bundled with Expo Go), `better-sqlite3` (data-layer tests, dev only).
- GLOSSARY.md will need an update at archive: the "no type" decision, the anxiety and depression overlap, and a wider definition of *Anxious thought* than "what the user expects will happen".
- ARCHITECTURE.md will need an update at archive: `better-sqlite3` moves from Deferred to set up; the State row changes from Drizzle live queries to repository reads with a change counter; the meaning of a feature's `data/` folder is settled; the UI row's "no component library" gains one exception, the native slider.
