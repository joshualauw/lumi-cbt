---
status: done
depends_on: []
---

# Design

## Context

`BackupDao.readAll()` already reads all eight data tables in a single consistent transaction into a `DatabaseSnapshot`. Every exercise (`control_check`, `body_feelings`, `detective`, `predict_the_outcome`, `brace_yourself`) and supplement (`coping_kit`, `knowing_yourself`, `people_around_me`, `assertiveness_regulator`, `positive_goals`) already has pure-Dart decoding/parsing helpers under `lib/features/*/logic/`, and Diary has `Mood` and `DailyBasics` helpers under `lib/features/diary/logic/`.

This ticket builds the pure-Dart report model, date-range scoping and summary aggregations, and the PDF document builder so T002 can wire it into Settings without duplicating business logic in widgets.

## Goals / Non-Goals

**Goals:**
- Define a `PdfDateRange` (nullable `start`/`end` local `DateTime` dates; `null` means All time) and a pure-Dart `buildPdfReportModel(DatabaseSnapshot, {PdfDateRange? range, required DateTime exportedAt})` function.
- Compute Page 1 Overview metrics (Thoughts summary + Diary summary) and section payloads strictly according to `specs/pdf-export/spec.md`.
- Render a clean, multi-page A4 PDF (`Uint8List`) using `package:pdf` with bundled Unicode-capable TTF fonts and vector mood faces (never numeric mood scores).
- Keep the generator 100% pure Dart and offline-testable in `flutter_test`.

**Non-Goals:**
- Settings UI, dialog widgets, or `file_picker` wiring (handled in T002).
- Database schema changes or new Drift DAOs (reuse `BackupDao.readAll()`).
- Direct printing (`printing` package) or in-app PDF viewing.

## Decisions

### 1. PDF library: `pdf` (`^3.13.1`) without `printing`
- **Choice**: Add `pdf: ^3.13.1` to `pubspec.yaml`; do not add `printing`.
- **Rationale**: `pdf` is pure Dart, works completely offline, adds zero native Android/Gradle/NDK configuration, and outputs `Uint8List` bytes that plug straight into `FilePicker.saveFile`. `printing` is only needed for OS print spools or raster previews, which are out of scope.
- **Alternative**: Generating HTML/Markdown — rejected because the user specifically wants a ready-to-read PDF packet for therapy.
- **Architecture note**: Adds `pdf` as a new library in `ARCHITECTURE.md` and resolves the deferred `Readable export (PDF or JSON)` item.

### 2. Bundled Unicode TTF fonts + vector mood faces
- **Choice**: Bundle an open-source Latin/Unicode sans-serif font pair (Regular + Bold TTF, e.g. Inter or Noto Sans) in `assets/fonts/` and load them via an injectable `PdfFontLoader` seam (defaulting to `rootBundle.load(...)`, overridable in unit tests). Draw the six `Mood` faces (`awful`..`great`) as crisp vector paths via `pw.CustomPaint`.
- **Rationale**: `pdf`'s built-in Helvetica fails on curly quotes, em-dashes, and non-Latin-1 characters commonly typed on mobile keyboards. Standard PDF fonts also cannot render color emoji glyphs, so vector faces + text labels (`Awful`, `Bad`, `Meh`, `Okay`, `Good`, `Great`) stay printable and honor the rule that Mood is never shown as a number.
- **Architecture note**: Adds `assets/fonts/` for offline PDF typography (UI still uses system font).

### 3. Date-range scoping rules (pure Dart)
- **Thoughts**:
  - For All time: include all thoughts.
  - For Custom range `[start, end]` (inclusive local dates): include thoughts where local date of `createdAt <= end`.
  - **Belief rating progression**:
    - All ratings sorted ascending by `createdAt`.
    - For Custom range: the **entering baseline** is the latest rating with local date `<= start` (if any), followed by all ratings with local date in `(start, end]`; if the thought was created inside `[start, end]`, its first rating is its capture rating and subsequent ratings in `[start, end]` follow.
    - A thought counts as **rescored in range** when it has a distinct baseline and a later rating inside `[start, end]` (or 2+ ratings for All time); **average belief shift** is computed across those rescored thoughts (`avgLatest - avgStart`).
    - **Current belief-band breakdown** uses each included thought's latest rating as of `end` (1–4 Comfortable, 5–7 Manageable, 8–10 Unapproachable).
  - **Exposures & comparisons**: include only exposures with `day` inside `[start, end]` (or all for All time), paired with their `ExposureComparisons`.
  - **Exercises**: include all attempted `ExerciseRecords` for each included thought (decoded via existing exercise answer parsers + `doneness`), since exercises do not store edit history.
- **Diary**:
  - Include every distinct `day` in `[start, end]` (or all days for All time) that has a `DiaryEntry`, a `DailyBasicsLog`, or at least one `Exposure`.
  - Diary Overview computes: days logged (with diary entry), daily basics days logged, mood distribution across the 6 `Mood` labels, mood-over-time points sorted by `day`, average sleep hours + min/max, movement counts (`Active`/`Light`/`None`), and eating counts (`Good`/`Okay`/`Bad`).
- **Supplements**:
  - Always include all five supplements in full.
  - Positive goals are all included regardless of their month/year period, ordered by `createdAt` (newest or oldest consistently) rather than filtered by goal date.

### 4. File placement and palette
- Place `pdf_report_model.dart` (data classes + scoping/aggregation) and `pdf_report_generator.dart` (PDF widget tree + vector mood faces + mood trend chart) under `lib/features/settings/logic/`.
- Reuse Lumi's matte green accent (`#3F6148`) and neutral grays via `PdfColor.fromInt(...)` (kept in `pdf_report_generator.dart` or derived from `lib/theme/` seed constant so `test/theme/no_hardcoded_colors_test.dart` stays green).

## Risks / Trade-offs

- **Large data sets causing multi-page overflow** → Use `pw.MultiPage` with non-monolithic children (never wrap an entire section in a single `pw.Column` that cannot split across pages); keep individual thought/day cards compact and allow natural page breaks between items.
- **Malformed or legacy JSON in exercise/supplement records** → Reuse existing tolerant decoders (`fromJson` / legacy split helpers) and fall back gracefully to empty/omitted text instead of throwing during export.
- **Long text / special Unicode characters** → Bundled TTF font handles standard Unicode; strip or replace unsupported surrogate-pair color emojis in free-text fields if the bundled TTF lacks emoji glyphs so PDF generation never throws.
