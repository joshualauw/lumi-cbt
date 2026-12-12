---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` and `specs/` for motivation and requirements, and `ARCHITECTURE.md` for project foundations.

Existing supplements (`Coping kit`, `Things I like about me`, `People around me`, `Assertiveness regulator`) register in `supplementCatalog` (`lib/features/supplements/widgets/supplement_catalog.dart`), which automatically wires their card on `SupplementsScreen`, their info sheet (`SupplementInfoButton`), and their route (`/supplements/<slug>/open`) in `lib/app/router.dart`. Structured list supplements like `People around me` store per-item metadata as JSON in `supplement_items.details` using `SupplementItemsDao`.

## Goals / Non-Goals

**Goals:**
- Add `Positive goals` as the fifth supplement card in `supplementCatalog` (`Icons.flag_outlined`, slug `positive-goals`, key `positive_goals`).
- Build `PositiveGoalsScreen` with a `Monthly` / `Yearly` `SegmentedButton`, a `< period >` stepper supporting past and future months/years, a creation-ordered checklist with 1-tap checkbox toggling, a completion summary (`"X of Y done"`), a `+` FAB (`Add goal`), an `Add goal` / `Edit goal` single-field dialog, and a per-card ellipsis menu (`Edit`, `Delete` with `confirmDelete`).
- Persist all goals in `supplement_items` with JSON `details` so Backup export/import and Delete everything work automatically with zero schema changes.

**Non-Goals:**
- Adding a new Drift table or migration.
- Daily/weekly goal scopes, goal notes, due dates, notifications, or a month/year jump picker dialog.

## Decisions

1. **Storage in `supplement_items` with JSON `details` (no DB migration)**
   - Add `SupplementKeys.positiveGoals = 'positive_goals'` in `lib/features/supplements/logic/supplement_keys.dart`.
   - Store each goal as a `SupplementItem` where `title` is the trimmed goal text and `details` is JSON:
     `{"scope":"monthly"|"yearly","period":"YYYY-MM"|"YYYY","done":true|false}`.
   - Pure-Dart model & helpers in `lib/features/supplements/logic/positive_goals.dart`:
     - `enum GoalScope { monthly, yearly }`
     - `class PositiveGoalDetails` (`toJsonString()`, `fromJson()` with safe fallback)
     - `class PositiveGoalEntry` (wraps `SupplementItem` + parsed `PositiveGoalDetails`)
     - Period helpers: `monthPeriodKey(int year, int month)` (`"YYYY-MM"`), `yearPeriodKey(int year)` (`"YYYY"`), `formatMonthPeriod(int year, int month)` (e.g. `"December 2026"`), `stepMonth(int year, int month, int delta)`, `positiveGoalTitleError(String raw)` (`'Enter a goal'` when trimmed empty).
   - *Alternative considered*: Dedicated `positive_goals` Drift table. Rejected because `supplement_items` already handles ordered CRUD, JSON backup/import, and Delete everything cleanly, matching `People around me`.

2. **Clock injection & Riverpod providers**
   - Add `positiveGoalsClockProvider = Provider<DateTime Function()>((ref) => DateTime.now)` in `lib/features/supplements/providers/supplement_providers.dart` (matching `diaryClockProvider`) so widget tests can pin "today" deterministically.
   - Add `positiveGoalsProvider = StreamProvider<List<PositiveGoalEntry>>` watching `supplementItemsDao.watchItems(SupplementKeys.positiveGoals, newestFirst: false)` (creation order, oldest first) and mapping each row to `PositiveGoalEntry.fromItem`.

3. **Screen state & period navigation (`PositiveGoalsScreen`)**
   - `ConsumerStatefulWidget` holding session-only UI state: `_scope` (`GoalScope.monthly` initially), `_selectedYear`, `_selectedMonth` (initialized from `positiveGoalsClockProvider`).
   - Switching `Monthly` ↔ `Yearly` keeps `_selectedYear` coherent (defaulting to current year on initial open, and preserving the viewed year when toggling back and forth).
   - Period header row: 48×48 previous `IconButton` (`Icons.chevron_left`, tooltip `'Previous month'` / `'Previous year'`), centered `titleMedium` label (`December 2026` or `2026`), 48×48 next `IconButton` (`Icons.chevron_right`, tooltip `'Next month'` / `'Next year'`). Both arrows stay enabled for past and future periods.
   - When the filtered list for the active `(scope, period)` is non-empty, show a muted `labelLarge` progress line (`'$doneCount of ${goals.length} done'`) above the checklist cards. When empty, show a centered invitation (`'No goals for $periodLabel yet. Tap + to add one.'`).

4. **Goal row card (`PositiveGoalCard`) & single-field dialog (`showPositiveGoalDialog`)**
   - `PositiveGoalCard` (`Card.outlined`): `Row` with a 48×48 `Checkbox` (with explicit semantics announcing title + checked/unchecked state), an `Expanded` full-text `Text` (no `maxLines`/ellipsis; when `done`, `TextDecoration.lineThrough` and `colorScheme.onSurfaceVariant`), and a 48×48 `PopupMenuButton` (`tooltip: 'Goal actions'`, `Edit` with `editIcon`, `Delete` with `deleteIcon`).
   - Tapping the checkbox calls `supplementItemsDao.updateItem(item.id, title: item.title, details: toggledDetails.toJsonString())` directly — preserving `createdAt` so the goal keeps its exact position in the list.
   - `showPositiveGoalDialog`: mirrors `showCopingMethodDialog` with one `TextField` (`labelText: 'Goal'`, `autofocus: true`, `textCapitalization: TextCapitalization.sentences`, `textInputAction: TextInputAction.done`, submitting on Enter or `Save`).

5. **No `ARCHITECTURE.md` deviation**
   - Uses existing Drift DAO, Riverpod, GoRouter, Material 3, and `supplementCatalog` patterns with no new packages or structural rules.

## Risks / Trade-offs

- **Malformed JSON in `details` from hand-edited backup** → `PositiveGoalDetails.fromJson` safely falls back rather than throwing, preventing screen crashes.
- **Theme guard test (`no_hardcoded_colors_test.dart`)** → All new widgets use only `Theme.of(context).colorScheme` tokens.
