---
status: done
depends_on: [T001]
---

# Design

## Context

Settings > Storage currently renders three tiles (`Export data`, `Import data`, `Delete everything`) in `StorageSection`, orchestrated by `StorageActions` (`storageActionsProvider`) and `BackupFileService` (`FilePicker.saveFile` with `mimeType: 'application/json'`).

This ticket adds the `Export as PDF` tile, its date-range dialog, and the PDF save action using T001's report model and generator.

## Goals / Non-Goals

**Goals:**
- Add `Export as PDF` to `StorageSection` between `Export data` and `Import data`, with a distinct document icon (`Icons.picture_as_pdf_outlined` or `Icons.description_outlined`), shared busy-state disabling, and updated privacy note covering all exported files.
- Add `showPdfExportDialog(BuildContext context, {DateTime? now})` returning a `PdfExportChoice` (`allTime` or `PdfDateRange(start, end)`), or `null` when dismissed/cancelled.
- Extend `BackupFileService.save(...)` with an optional `mimeType` parameter (defaulting to `'application/json'`) so PDF export passes `'application/pdf'` without adding a second file-picker service.
- Add `StorageActions.exportPdf(PdfDateRange? range)` reading `BackupDao.readAll()`, generating PDF bytes via T001, saving as `lumi-report-YYYY-MM-DD.pdf`, and returning `'PDF report saved'` / `'Could not save the PDF report'` / `null`.

**Non-Goals:**
- Changing JSON Backup format or import validation.
- Selective section checkboxes (decided out of scope; all exports include Overview, Thoughts, Diary, and Supplements).

## Decisions

### 1. Date-range dialog UX (`lib/features/settings/widgets/pdf_export_dialog.dart`)
- **Choice**: `AlertDialog` titled `"Export as PDF"` with two radio-style `ListTile` rows (`minTileHeight: 48`): **All time** (default) and **Custom range**. When **Custom range** is selected, reveal two tappable date rows (`Start date` and `End date`, each >= 48dp high) that open Material `showDatePicker`.
- **Defaults for Custom range**: Default `end` to today (`now`) and `start` to 30 days before `now` (e.g. `now - 30 days`), so switching to Custom range immediately has a sensible, valid 1-month window without forcing two taps just to test it.
- **Validation**: Constrain `Start date` picker `lastDate` to `end` (or auto-adjust / disable `Export PDF` if `start.isAfter(end)`) so an invalid range can never be submitted.
- **Actions**: `Cancel` (pops `null`) and `Export PDF` (pops `PdfExportRequest(range: ...)`), both >= 48dp high.

### 2. Reusing `BackupFileService` for PDF save
- **Choice**: Add `String mimeType = 'application/json'` to `BackupFileService.save({required String fileName, required Uint8List bytes, String mimeType = 'application/json'})`.
- **Rationale**: Keeps one file-picker seam for Settings tests and avoids duplicate fake services. Existing Backup callers and tests keep working unchanged.

### 3. Keeping UI responsive during PDF generation
- **Choice**: `StorageActions.exportPdf` sets `state = true` (disabling all four Storage tiles and showing the `LinearProgressIndicator`), builds the report model, generates PDF bytes, and calls `save(...)`, then resets `state = false` in `finally`.
- **Font loading**: Inject a `pdfFontLoaderProvider` so widget tests can run fast with lightweight test fonts or mocked bytes without flaky asset issues, while production loads bundled TTFs from `rootBundle`.

## Risks / Trade-offs

- **Existing `settings` widget tests asserting 3 Storage tiles or exact privacy note text** → Update existing Settings tests alongside adding new PDF export tests so both `SE-*` and `PE-*` scenarios are verified.
