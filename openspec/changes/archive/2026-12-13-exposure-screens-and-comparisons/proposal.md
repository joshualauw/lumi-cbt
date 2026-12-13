# Proposal

## Why

Exposures are currently logged in a bottom sheet and dialog, and tapping an exposure jumps straight between the Diary and Thought Detail rather than opening the exposure itself. Giving exposures dedicated Add/Edit and Detail screens lets the user review each exposure in its own view and compare what actually happened against each attempted exercise on the parent thought ("playbook vs reality").

## What Changes

- **BREAKING — Replace exposure sheet and dialog with dedicated Add/Edit screens**:
  - Remove the "Which thought did you face?" bottom sheet and the "How did it go?" dialog.
  - Add an **Add exposure** screen (opened from Diary's `Add exposure`) with a thought dropdown picker, score slider (0–10), optional note field, and **Save** button; saving returns to the Diary. Thoughts that already have an exposure on that day appear in the dropdown as read-only/disabled entries carrying their `Logged n/10` badge.
  - Add an **Edit exposure** screen (opened from Exposure Detail's Edit action or a Diary exposure row's `Edit` menu item) showing the thought as read-only, with the saved score and note editable and a **Save** button.
- **BREAKING — Add Exposure Detail screen and route exposure taps to it**:
  - Tapping an exposure sub-tile in the **Diary** or an exposure card on **Thought Detail** now opens the **Exposure Detail** screen instead of jumping directly between Diary and Thought Detail.
  - Exposure Detail shows Edit and Delete actions in its app bar, followed by the exposure date, parent thought (`ThoughtQuoteCard`), score (`n/10`), optional note, and an **Exercise comparisons** section.
  - The Exercise comparisons section lists only the parent thought's **attempted** exercises (in catalog order), each showing its icon, name, whether it has been compared, and the saved `How it compared` text underneath when present.
- **Add Exercise Comparison screen**:
  - Tapping any attempted exercise row on Exposure Detail opens a single combined **Comparison** screen (no separate edit mode, and no info, edit, or delete actions in the app bar).
  - The upper content mirrors the exercise's read-only view (`ThoughtQuoteCard` + the exercise's read-only answer sections).
  - Below a clear gap and a **`Comparison`** section heading sit the exposure's summary/text (date, score, and note when written), a **`How it compared`** multiline textarea, and a direct **Save** button. Saving empty text clears the comparison.
- **Persist comparisons in SQLite, Backup, and Delete everything**:
  - Add an `exposure_comparisons` table (Drift schema v14) keyed uniquely by `(exposureId, exercise)`, cascading on exposure/thought deletion and cleaned up when an exercise record is deleted from a thought.
  - Export, validate, and restore `exposureComparisons` in JSON Backups (optional for older backups), and clear them atomically in `Delete everything`.

## Capabilities

### New Capabilities

- `exposure-comparisons`: per-exposure reflection against each attempted exercise on the parent thought, listed on Exposure Detail and edited directly on a combined Comparison screen, with cascade cleanup when exercises or exposures are deleted.

### Modified Capabilities

- `exposures`: replace the thought-picker sheet and `How did it go?` dialog with Add/Edit exposure screens (dropdown thought picker with read-only `Logged n/10` items on Add, read-only thought on Edit, returning to Diary on save), add Exposure Detail, and open Exposure Detail when tapping a Diary exposure row.
- `exposure-history`: open Exposure Detail when tapping an exposure card on Thought Detail instead of jumping to the Diary, and update the card's spoken label accordingly.
- `data-backup`: export, validate, and import `exposureComparisons` alongside existing lists, keeping the list optional for backups made before this change.
- `delete-everything`: remove all `exposure_comparisons` rows atomically with the rest of the user's data.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | exposure-comparisons-storage-and-backup | — | Add `ExposureComparisons` table (Drift schema v14 + step migration), `ExposureComparisonsDao`, cleanup on exercise record deletion, and Backup export/import + Delete everything support with unit, DAO, migration, and codec tests |
| T002 | exposure-form-and-detail-screens | T001 | Replace thought-picker sheet and `How did it go?` dialog with `ExposureFormScreen` (Add/Edit) and `ExposureDetailScreen`, wire routes and Diary/Thought Detail tap navigation, and update exposure widget tests |
| T003 | exercise-comparison-screen | T002 | Extract shared read-only exercise section builders, render the Exercise comparisons list on `ExposureDetailScreen`, add `ExerciseComparisonScreen` with the `Comparison` section and direct save, and add comparison widget tests |

## Impact

- **Users and features** (`GLOSSARY.md`): Me and Therapist.
  - Updates `Exposures` feature: exposures have dedicated Add/Edit and Detail screens opened from Diary or Thought Detail, and each exposure can be compared against the parent thought's attempted exercises.
  - Proposed new Glossary term: **Exercise comparison** — a reflection saved on one exposure comparing what actually happened against one attempted exercise of the parent thought (`How it compared`), at most one per exposure and exercise.
  - Updates `Backup` and `Delete everything` terms to include exercise comparisons.
- **Out of scope**: comparing an exposure against unattempted exercises, editing an exercise's answers from the Comparison screen, changing an exposure's thought or day during Edit, adding an exposure directly from Thought Detail, or keeping edit history of comparisons.
- **Code & data**: `lib/db/` (`tables/exposure_comparisons.dart`, `daos/exposure_comparisons_dao.dart`, `daos/exercise_records_dao.dart`, `daos/backup_dao.dart`, `app_database.dart` v14, `drift_schemas/`), `lib/app/router.dart`, `lib/features/exposures/`, `lib/features/exercises/` (reusable read-only section builders), `lib/features/settings/logic/backup_codec.dart`, and mirroring tests under `test/`.
- **UI**: yes (`mockup.html` is expected, showing Add Exposure with the thought dropdown and `Logged n/10` badges, Exposure Detail with the Exercise comparisons list, and Exercise Comparison with parent exercise content separated from the `Comparison` section, in Light and Dark themes).
