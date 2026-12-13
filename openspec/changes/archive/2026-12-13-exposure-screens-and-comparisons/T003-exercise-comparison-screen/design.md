---
status: done
depends_on: [T002]
---

# Design

## Context

See `proposal.md` and `specs/` for motivation and requirements, and `ARCHITECTURE.md` for project foundations.

All 5 exercises (`Control check`, `Body feelings`, `Detective`, `Predict the outcome`, `Brace yourself`) register in `exerciseCatalog` (`lib/features/exercises/widgets/exercise_catalog.dart`) and render read-only views through `ExerciseViewScaffold<T>` with a `ThoughtQuoteCard` and a `sectionsBuilder(T answers)` list of widgets. T001 provides `ExposureComparisonsDao` and T002 provides `ExposureDetailScreen`.

## Goals / Non-Goals

**Goals:**
- Expose each exercise's read-only answer section builder on `ExerciseInfo` so `ExerciseViewScaffold` and `ExerciseComparisonScreen` render identical read-only exercise content without duplication.
- Add `ExposureComparisonsSection` to `ExposureDetailScreen`, listing only the parent thought's attempted exercises with icon, name, compared status, and saved `How it compared` text underneath.
- Build `ExerciseComparisonScreen` at `/exposures/:id/compare/:slug` showing the parent thought card + exercise read-only sections, separated by a clear gap from a `Comparison` section containing the exposure details, `How it compared` textarea, and a direct `Save` button.

**Non-Goals:**
- Showing unattempted exercises on Exposure Detail.
- Editing exercise answers or exposure score/note from the Comparison screen.

## Decisions

1. **Shared read-only section builders on `ExerciseInfo` (`lib/features/exercises/`)**
   - Extract each exercise screen's `sectionsBuilder` into a top-level function in its screen or widgets file:
     - `buildControlCheckSections(ControlCheckAnswers)`
     - `buildBodyFeelingsSections(BodyFeelingsAnswers)`
     - `buildDetectiveSections(DetectiveAnswers)`
     - `buildPredictOutcomeSections(PredictOutcomeAnswers)`
     - `buildBraceYourselfSections(BraceYourselfAnswers)`
   - Add `final List<Widget> Function(String rawAnswers) readOnlySectionsBuilder;` to `ExerciseInfo` in `lib/features/exercises/widgets/exercise_catalog.dart` (each entry decodes its `*Answers.fromJson(rawAnswers)` and delegates to its `build*Sections`).
   - Add a small lookup helper `ExerciseInfo? exerciseBySlug(String slug)` in `exercise_catalog.dart`.
   - *Alternative considered*: Parameterizing `ExerciseViewScaffold` with an optional `comparisonFooter` or creating 5 separate comparison screen classes. Rejected because `readOnlySectionsBuilder` gives one single `ExerciseComparisonScreen` that works automatically for all 5 exercises and any future exercise added to `exerciseCatalog`.

2. **Providers (`lib/features/exposures/providers/exposure_providers.dart`, `lib/features/exercises/providers/exercise_providers.dart`)**
   - Add `exposureComparisonsDaoProvider`, `exposureComparisonsProvider` (`StreamProvider.family<Map<String, ExposureComparison>, int>`), and `exposureComparisonProvider` (`StreamProvider.family<ExposureComparison?, ({int exposureId, String exerciseKey})>`).
   - Add `rawExerciseRecordProvider` (`StreamProvider.family<String?, ({int thoughtId, String exerciseKey})>`) in `exercise_providers.dart` watching `exerciseRecordsDao.watchRecord(thoughtId, exerciseKey)` so `ExerciseComparisonScreen` observes live edits and deletions of the parent exercise record.

3. **`ExposureComparisonsSection` on `ExposureDetailScreen` (`lib/features/exposures/widgets/exposure_comparisons_section.dart`)**
   - Mounted at the bottom of `ExposureDetailScreen`'s `ListView` (after the note card, or after `ThoughtQuoteCard` when note is empty), preceded by `SizedBox(height: Spacing.xl)`.
   - Watches `thoughtExercisesProvider(thoughtId)` (filtering `doneness != null`, preserving `exerciseCatalog` order) and `exposureComparisonsProvider(exposureId)`.
   - Renders heading `'Exercise comparisons'` (`titleMedium`) + `SizedBox(height: Spacing.sm)`.
   - When no exercise is attempted: `Card.outlined` with muted text `'No exercises attempted on this thought yet.'`.
   - For each attempted exercise: `Card.outlined` with `InkWell` (`minHeight: 56`, >= 48 touch target):
     - Header row: `Icon(exercise.icon, color: colors.primary)` + `SizedBox(width: Spacing.md)` + `Expanded(Text(exercise.name, style: theme.textTheme.titleSmall))` + status badge (`'Compared'` in `primaryContainer`/`onPrimaryContainer` when saved, `'Not compared'` in `surfaceContainerHighest`/`onSurfaceVariant` when absent) + `Icon(Icons.chevron_right, color: colors.onSurfaceVariant)`.
     - When compared: `SizedBox(height: Spacing.sm)` + full saved `comparison.body` (`bodyMedium` / `bodyLarge`, no truncation).
     - Explicit `Semantics(container: true, button: true, excludeSemantics: true, label: ...)` announcing `'$name, Compared, $body'` or `'$name, Not compared'`.
     - Tapping pushes `/exposures/$exposureId/compare/${exercise.slug}`.

4. **`ExerciseComparisonScreen` (`lib/features/exposures/screens/exercise_comparison_screen.dart`) & route**
   - Route in `lib/app/router.dart`: `/exposures/:id/compare/:slug`.
   - Resolves `exerciseBySlug(slug)`; closes cleanly if slug is unknown, or if `exposureProvider(exposureId)`, `thoughtProvider(exposure.thoughtId)`, or `rawExerciseRecordProvider(...)` resolves to `null`.
   - AppBar: `AppBar(title: Text(exercise.name))` with **no** `actions` (no info, edit, or delete buttons).
   - Body (`SafeArea` + `ListView(padding: EdgeInsets.all(Spacing.lg), keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag)`):
     1. `ThoughtQuoteCard(thought: summary)`
     2. For each section in `exercise.readOnlySectionsBuilder(rawJson)`: `SizedBox(height: Spacing.xl)` + `section`
     3. Clear visual boundary separating parent exercise content from the comparison area:
        - `SizedBox(height: Spacing.xxl)` + `Divider()` + `SizedBox(height: Spacing.xl)`
     4. **`Comparison` section**:
        - Heading: `Text('Comparison', style: theme.textTheme.titleLarge)`
        - `SizedBox(height: Spacing.md)`
        - Exposure summary container (borderless tonal `colors.surfaceContainerLow`, `BorderRadius.circular(12)`, `Padding(Spacing.lg)`):
          - Top row: `Expanded(Text(formatDayLong(date), style: theme.textTheme.titleSmall?.copyWith(color: colors.onSurfaceVariant)))` + `ScorePill(score: exposure.score)`
          - When `exposure.note.isNotEmpty`: `SizedBox(height: Spacing.sm)` + `Text(exposure.note, style: theme.textTheme.bodyLarge)`
        - `SizedBox(height: Spacing.lg)`
        - `TextField` (`controller: _comparisonController`, `minLines: 4`, `maxLines: null`, `keyboardType: TextInputType.multiline`, `textCapitalization: TextCapitalization.sentences`, `InputDecoration(labelText: 'How it compared', alignLabelWithHint: true, border: OutlineInputBorder())`)
        - `SizedBox(height: Spacing.lg)`
        - Full-width `FilledButton` (`minimumSize: Size.fromHeight(48)`, `'Save'`, disabled only while `_saving`)
   - Controller initializes once from the initial `exposureComparisonProvider` load (so background emissions cannot wipe in-progress edits).
   - Tapping **Save** calls `exposureComparisonsDao.saveComparison(exposureId: exposureId, exercise: exercise.key, text: _comparisonController.text.trim())` (which upserts non-empty text or deletes when blank) and navigates back via `popOrGo(context, '/exposures/$exposureId')`.

5. **No `ARCHITECTURE.md` deviation**
   - Reuses existing `exerciseCatalog`, `ThoughtQuoteCard`, `ScorePill`, `go_router`, and Riverpod patterns with zero new packages or structural rule changes.

## Risks / Trade-offs

- **Parent exercise edited while Comparison screen is open** → Because `rawExerciseRecordProvider` is a live stream and `_comparisonController` initializes once, updated exercise sections stay current while typed comparison text is preserved.
- **Theme guard test (`no_hardcoded_colors_test.dart`)** → All badges, tonal containers, and dividers use `Theme.of(context).colorScheme` tokens exclusively.
