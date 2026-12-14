# Tasks

## 1. Settings Storage Section and File Service

- [x] 1.1 [feat] Update `lib/features/settings/widgets/storage_section.dart` to show Export data, Export as PDF (`Icons.description_outlined`), Import data, and Delete everything in order, disable all four while `busy`, and update the privacy note to cover exported files (matches mockup frames `f1` and `f4`) — verify `flutter analyze` passes
- [x] 1.2 [feat] Extend `BackupFileService.save(...)` in `lib/features/settings/logic/backup_file_service.dart` with optional `mimeType` (default `'application/json'`) and add `pdfFontLoaderProvider` and `StorageActions.exportPdf(PdfDateRange? range)` in `lib/features/settings/providers/storage_providers.dart` saving `lumi-report-YYYY-MM-DD.pdf` with `'application/pdf'` — verify `flutter analyze` passes
- [x] 1.3 [test] Update and add Settings widget and provider tests in `test/features/settings/` covering section order, four Storage tiles and icons, updated privacy note, busy disabling during PDF export, suggested filename, save/cancel/error snackbars, empty database export, and unchanged stored data — verify tests pass (covers SE-001, SE-002, SE-003, SE-004, SE-005, SE-006, SE-007, SE-010, SE-011, PE-005, PE-006, PE-007, PE-008, PE-009, PE-010)

## 2. Export as PDF Date-Range Dialog and Wiring

- [x] 2.1 [feat] Create `lib/features/settings/widgets/pdf_export_dialog.dart` (`showPdfExportDialog`) with All time (default) and Custom range choices, Start date and End date pickers constrained so start is on or before end, 48dp touch targets, and Cancel / Export PDF actions (matches mockup frames `f2` and `f3`), and wire it to `StorageSection.onExportPdf` in `lib/features/settings/screens/settings_screen.dart` — verify `flutter analyze` passes
- [x] 2.2 [test] Add widget tests in `test/features/settings/widgets/pdf_export_dialog_test.dart` covering default All time selection, toggling Custom range and picking dates, invalid range prevention, cancel/outside/back dismissal, and 48dp touch targets — verify tests pass (covers PE-001, PE-002, PE-003, PE-004, PE-024)

## Workflow follow-up

- Delete throwaway `test/mockups/add-pdf-export_mockup.dart` before archiving (keep `mockup.html` and `frames/*.png`).
- Set `T002-settings-pdf-export-ui/design.md` frontmatter `status: done` once all tasks pass.
- Run `flutter test` and `flutter analyze` before `/opsx-archive`.
