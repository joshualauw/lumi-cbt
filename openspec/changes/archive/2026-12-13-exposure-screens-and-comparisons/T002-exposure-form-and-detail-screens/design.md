---
status: done
depends_on: [T001]
---

# Design

## Context

See `proposal.md` and `specs/` for motivation and requirements, and `ARCHITECTURE.md` for project foundations.

Currently, Diary's `ExposuresCard` (`lib/features/exposures/widgets/exposures_card.dart`) launches `showThoughtPickerSheet` followed by `showExposureDialog`, and tapping an exposure sub-tile pushes `/thoughts/${exposure.thoughtId}`. On Thought Detail, `ThoughtExposuresSection` (`lib/features/exposures/widgets/thought_exposures_section.dart`) calls `showDiaryDay` when an exposure card is tapped. T001 adds `ExposuresDao.watchById(int id)` and the comparisons storage layer.

## Goals / Non-Goals

**Goals:**
- Replace `ThoughtPickerSheet` and `ExposureDialog` with dedicated `ExposureFormScreen` (Add and Edit modes) and `ExposureDetailScreen`.
- Register `/diary/:day/exposures/new`, `/exposures/:id`, and `/exposures/:id/edit` in `lib/app/router.dart`.
- Route exposure taps from both Diary (`ExposuresCard`) and Thought Detail (`ThoughtExposuresSection`) to `/exposures/:id`.
- Remove unused `exposure_dialog.dart` and `thought_picker_sheet.dart`, and update all exposure and exposure-history tests.

**Non-Goals:**
- Rendering the Exercise comparisons list on `ExposureDetailScreen` or building `ExerciseComparisonScreen` (handled in T003).

## Decisions

1. **Routes (`lib/app/router.dart`)**
   - `/diary/:day/exposures/new` → `ExposureFormScreen.add(day: day)` (mirrors `/diary/:day/edit` and `/diary/:day/basics`).
   - `/exposures/:id` → `ExposureDetailScreen(exposureId: id)` (mirrors `/thoughts/:id`).
   - `/exposures/:id/edit` → `ExposureFormScreen.edit(exposureId: id)` (mirrors `/thoughts/:id/edit`).

2. **Providers (`lib/features/exposures/providers/exposure_providers.dart`)**
   - Add `exposureProvider = StreamProvider.family<Exposure?, int>` backed by `exposuresDao.watchById(id)`.

3. **`ExposureFormScreen` (`lib/features/exposures/screens/exposure_form_screen.dart`)**
   - Single screen widget with named constructors `ExposureFormScreen.add({required String day})` and `ExposureFormScreen.edit({required int exposureId})`, sharing the score slider, note field, and Save button layout.
   - **Add mode**:
     - Validates `day` (`parseDayKey(day)` valid and not after `diaryClockProvider` today); invalid dates close back to `/diary` (matching `DiaryEntryScreen`).
     - AppBar title: `'Add exposure'`.
     - Watches `thoughtsProvider` (newest first) and `exposuresForDayProvider(day)` (indexed by `thoughtId`).
     - If `thoughts.isEmpty`, displays `'You have no thoughts yet. Capture one in Thoughts first.'` in place of the dropdown, keeping Save disabled.
     - Otherwise renders a Material 3 `DropdownButtonFormField<int>` (`isExpanded: true`, `itemHeight: null`, `OutlineInputBorder`, `labelText: 'Thought'`, `hint: Text('Choose a thought')`) where each `DropdownMenuItem<int>` shows the thought's `situation` and `anxiousThought`:
       - Thoughts already logged on `day` have `enabled: false` and render a trailing `'Logged n/10'` pill (matching the previous sheet's visual badge and color tokens) with muted text so they are clearly read-only.
       - `selectedItemBuilder` shows the chosen thought's `situation` and `anxiousThought` cleanly in the closed field.
     - *Alternative considered*: Custom `InkWell` + modal bottom sheet or `DropdownMenu<int>`. Rejected because the user explicitly asked for a dropdown picker instead of a bottom sheet, and `DropdownButtonFormField<int>` supports variable-height multi-line items (`itemHeight: null`) plus native disabled items (`enabled: false`) cleanly in both app and widget tests.
     - Below the dropdown: `RatingPicker` (`lowLabel: '0 = badly'`, `highLabel: '10 = great'`, `semanticLabel: 'Score'`, `unsetHint: 'Move the slider to choose a score'`), `TextField` (`labelText: 'Note (optional)'`, `minLines: 3`, `maxLines: null`), and full-width `FilledButton` (`minimumSize: Size.fromHeight(48)`, `'Save'`, enabled only when `_thoughtId != null && _score != null && !_saving`).
     - Save writes via `exposuresDao.saveExposure` and closes via `popOrGo(context, '/diary')`.
   - **Edit mode**:
     - Watches `exposureProvider(exposureId)` and `thoughtProvider(exposure.thoughtId)`; closes cleanly if missing.
     - AppBar title: `'Edit exposure'`.
     - Shows formatted date (`formatDayLong(date)`), then the parent thought in a read-only container (`situation` + `anxiousThought`, no belief rating, no dropdown).
     - Initializes `_score` and `_note` once from the loaded exposure (mirroring `DiaryEntryScreen` keying so stream updates cannot clobber typing).
     - Save writes via `exposuresDao.saveExposure` (updating in place, preserving `id` and `createdAt`) and closes via `popOrGo(context, '/exposures/$exposureId')`.

4. **`ExposureDetailScreen` (`lib/features/exposures/screens/exposure_detail_screen.dart`)**
   - Watches `exposureProvider(exposureId)` and `thoughtProvider(exposure.thoughtId)`. Uses `ref.listen` + post-frame close guard (matching `ExerciseViewScaffold`) to close cleanly via `popOrGo(context, '/diary')` if either disappears.
   - AppBar: title `'Exposure'`, actions `EditIconButton(tooltip: 'Edit exposure')` → `context.push('/exposures/$exposureId/edit')` and `DeleteIconButton(tooltip: 'Delete exposure')` → `confirmDelete` with title `'Delete this exposure?'` and message `'The exposure for ${formatDayShort(date)} will be deleted. This cannot be undone.'` (identical to Diary row menu, satisfying `DA-007`).
   - Extract shared helper `confirmAndDeleteExposure(BuildContext context, WidgetRef ref, {required int exposureId, required DateTime day})` in `lib/features/exposures/widgets/delete_exposure.dart` (mirroring `delete_thought.dart`) so Diary row menu and Exposure Detail share one confirmation dialog.
   - Body (`SafeArea` + `ListView(padding: EdgeInsets.all(Spacing.lg))`):
     1. Top row: `formatDayLong(date)` (`titleMedium`) + `ScorePill(score: exposure.score)`.
     2. `SizedBox(height: Spacing.lg)` + `ThoughtQuoteCard(thought: summary)`.
     3. When `exposure.note.isNotEmpty`: `SizedBox(height: Spacing.xl)` + `'Note'` (`titleMedium`) + `SizedBox(height: Spacing.sm)` + `Card.outlined` containing full note text (`bodyLarge`).
     4. Leave clean bottom slot in the `ListView` where T003 mounts `ExposureComparisonsSection`.
   - Never displays the thought's belief rating anywhere on the screen.

5. **Diary & Thought Detail navigation updates**
   - `ExposuresCard`: `Add exposure` → `context.push('/diary/$key/exposures/new')`; sub-tile tap → `context.push('/exposures/${exposure.id}')`; menu `Edit` → `context.push('/exposures/${exposure.id}/edit')`; menu `Delete` → `confirmAndDeleteExposure`.
   - `ThoughtExposuresSection`: card tap → `context.push('/exposures/${exposure.id}')`; spoken label changes suffix from `'opens in Diary'` to `'opens exposure detail'`.
   - Check whether `showDiaryDay` in `lib/features/diary/providers/diary_navigation.dart` has any remaining callers before removing; if unused, remove cleanly along with its dead test imports.

6. **No `ARCHITECTURE.md` deviation**
   - Uses existing `go_router`, Riverpod, Material 3, and feature folder rules (`screens/`, `widgets/`, `providers/`, `logic/`).

## Risks / Trade-offs

- **Updating existing tests** → `exposures` and `exposure-history` widget tests previously tested the sheet, dialog, and Diary↔Thought jumps. Rewrite/replace those tests to cover the new screens and navigation while preserving every surviving scenario code.
- **Long thought text inside `DropdownButtonFormField`** → Use `itemHeight: null`, `isExpanded: true`, and `Flexible`/`Expanded` inside dropdown rows so multi-line situation + anxious thought text wraps cleanly without RenderFlex overflow.
