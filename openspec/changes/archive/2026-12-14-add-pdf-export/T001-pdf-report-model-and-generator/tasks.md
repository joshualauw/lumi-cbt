# Tasks

## 1. Dependencies and Font Assets

- [x] 1.1 [feat] Add `pdf: ^3.13.1` to `pubspec.yaml` and bundle open-source Regular and Bold Unicode TTF fonts under `assets/fonts/` registered in `pubspec.yaml` — verify `flutter pub get` and `flutter analyze` succeed

## 2. PDF Report Model and Scoping

- [x] 2.1 [feat] Create `lib/features/settings/logic/pdf_report_model.dart` with `PdfDateRange`, `PdfReportModel`, and `buildPdfReportModel(DatabaseSnapshot, {PdfDateRange? range, required DateTime exportedAt})` implementing Page 1 Overview aggregations (Thoughts summary + Diary summary), Thoughts scoping (all thoughts created on or before `end`; baseline-to-range rescores; in-range exposures and comparisons; current attempted exercises with doneness), Diary in-range days (including basics-only and exposure-only days), and all five Supplements in full (all Positive goals ordered by `createdAt`) — verify `flutter analyze` passes
- [x] 2.2 [test] Add unit tests in `test/features/settings/logic/pdf_report_model_test.dart` covering All time vs custom range headers, Overview belief shift and Diary stats, earlier thoughts with in-range rescores and exposures, future thoughts excluded, attempted-only exercises, Diary range filtering and basics/exposure-only days, and all five Supplements including Positive goals regardless of goal period — verify tests pass (covers PE-009, PE-011, PE-012, PE-013, PE-014, PE-015, PE-016, PE-017, PE-018, PE-020, PE-021, PE-022, PE-023)

## 3. PDF Document Generator

- [x] 3.1 [feat] Create `lib/features/settings/logic/pdf_report_generator.dart` with an injectable `PdfFontLoader` seam and `generatePdfReport(PdfReportModel, {required PdfFontLoader loadFonts})` rendering Page 1 Overview (header, Thoughts summary with belief-band bars, Diary summary with vector mood faces, mood distribution, mood-over-time trend chart, and daily basics summary), followed by Thoughts, Diary (mood faces and labels only, never numbers), and Supplements sections via `pw.MultiPage` (matches mockup frames `f5`, `f6`, and `f7`) — verify `flutter analyze` and `test/theme/no_hardcoded_colors_test.dart` pass
- [x] 3.2 [test] Add unit tests in `test/features/settings/logic/pdf_report_generator_test.dart` generating PDF bytes for empty, All time, and custom-range datasets (including Unicode text and mood entries without numeric mood scores) and verifying valid `%PDF-` output without throwing — verify tests pass (covers PE-009, PE-011, PE-012, PE-019, PE-023)

## Workflow follow-up

- Set `T001-pdf-report-model-and-generator/design.md` frontmatter `status: done` once all tasks pass.
