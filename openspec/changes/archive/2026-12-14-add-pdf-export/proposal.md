# Proposal

## Why

Lumi currently exports only a raw JSON Backup for restoring the app, which cannot be read by the user or shown to their therapist in session. Adding a readable PDF export from Settings lets the user generate a clean, offline progress report—either for all time or a custom date range—to review themselves or share with their therapist.

## What Changes

- Add an **Export as PDF** action to Settings under the Storage section, alongside `Export data`, sharing the same offline `FilePicker.saveFile` flow and busy-state lock.
- Tapping **Export as PDF** opens a date-range dialog offering **All time** (default) or **Custom range** (`start` to `end`), then writes a suggested `lumi-report-YYYY-MM-DD.pdf` file without modifying any stored data.
- Build a readable, multi-section PDF report containing:
  1. **Page 1 — Overview**: Combined Thoughts summary (counts, belief shift across rescored thoughts, current belief-band breakdown, exposure count and average score) and Diary summary (days logged, mood distribution, mood-over-time trend, daily basics averages/counts).
  2. **Thoughts**: All thoughts created on or before the range end. A custom date range scopes each thought's changes (baseline belief rating entering the range to rescores inside the range, plus exposures and exercise comparisons inside the range), while attempted exercises show their current saved answers.
  3. **Diary**: Days within the date range showing mood (vector face and label, never a number), daily basics, diary text, and a compact exposure summary per day.
  4. **Supplements**: All five supplements (Coping kit, Knowing yourself, People around me, Assertiveness regulator, and all Positive goals regardless of goal period) in their current living state, scoped only by creation date when applicable.

## Capabilities

### New Capabilities

- `pdf-export`: Generating and saving a readable, offline PDF report of Lumi data with an optional date range, front-page Overview, and Thoughts, Diary, and Supplements sections.

### Modified Capabilities

- `settings`: Add the Export as PDF tile to the Storage section (updating tile order, busy locking, and privacy note wording so both backups and exported PDFs are covered).

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | pdf-report-model-and-generator | — | Build date-range scoping, Overview/section aggregations, and the pure-Dart PDF generator with bundled Unicode font and vector mood faces. |
| T002 | settings-pdf-export-ui | T001 | Add Export as PDF tile, date-range dialog, and save flow in Settings Storage with widget tests. |

## Impact

- **Affected `GLOSSARY.md` users/features**: Me (the user) and Therapist; extends Settings (Storage) and resolves the deferred readable export noted under Backup.
- **Proposed new/changed glossary terms**: Add **PDF report** (a readable, unencrypted PDF summary of the user's Thoughts, Diary, and Supplements for review or sharing with a therapist; cannot be imported back into Lumi). Update **Settings** Storage description to include Export as PDF alongside Export data (Backup).
- **Out of scope**: Selective per-module checkboxes, in-app PDF preview viewer, direct printing or cloud sharing, encryption/password-protecting PDFs, and re-importing PDFs.
- **Affected code/data areas**: `pubspec.yaml` (add `pdf` package and bundled TTF fonts), `lib/features/settings/` (PDF report model, PDF builder, date-range dialog, Storage section, StorageActions, file service MIME type), `test/features/settings/`. No database schema or migration changes.
- **UI**: yes
