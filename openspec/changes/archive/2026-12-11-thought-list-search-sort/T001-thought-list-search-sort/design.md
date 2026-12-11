---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` for motivation and scope, and `ARCHITECTURE.md` for project structure and conventions.

Today `ThoughtsScreen` (`lib/features/thoughts/screens/thoughts_screen.dart`) renders a plain `AppBar(title: const Text('Thoughts'))` above a `ListView` of `ThoughtRow` cards backed by `thoughtsProvider` (which streams `ThoughtsDao.watchThoughts()` ordered `created_at DESC, id DESC`). There is no search input, no sort control, and no session view-state provider for Thoughts.

## Goals / Non-Goals

**Goals:**
- Replace the `"Thoughts"` `AppBar` with a Material 3 pill search bar (`Icons.search`, `"Search"` input, conditional clear `Icons.close`, trailing `Icons.swap_vert` sort button, no hamburger or ellipsis).
- Implement the two-level right-aligned sort dropdown (`Created date` -> `Newest`/`Oldest`, `Belief rating` -> `Highest`/`Lowest`, `Priority` -> `Highest`/`Lowest`) with in-place back navigation and radio selection.
- Default session sort to `Priority: Highest` with newest-first tie-breaking (`createdAt DESC, id DESC`) and legacy `priority == null` thoughts always sorted last.
- Filter live by case-insensitive substring match against both `situation` and `anxiousThought`, with a distinct `"No thoughts match your search."` empty state.
- Keep all filtering and sorting in pure Dart over the reactive `thoughtsProvider` stream (zero DB schema or DAO changes).

**Non-Goals:**
- Persisting the chosen sort in `app_settings` (explicitly session-only).
- Changing `ThoughtRow` card layout, `ThoughtsDao` SQL queries, or Backup format.
- Searching inside exercises, exposures, or diary entries.

## Decisions

1. **Pure-Dart sort & search logic (`lib/features/thoughts/logic/thought_list_query.dart`)**
   - Define `ThoughtSortCategory { createdDate, beliefRating, priority }` and `ThoughtSort { createdNewest, createdOldest, beliefHighest, beliefLowest, priorityHighest, priorityLowest }` with display labels (`category.label`, `optionLabel`, `category` getter).
   - Provide `List<ThoughtSummary> applyThoughtListQuery(List<ThoughtSummary> thoughts, {required String query, required ThoughtSort sort})`:
     - Trims and lowercases `query`; when non-empty, keeps thoughts where `situation.toLowerCase().contains(q) || anxiousThought.toLowerCase().contains(q)`.
     - Copies and sorts using a deterministic comparator:
       - `createdNewest`: `b.createdAt.compareTo(a.createdAt)`, then `b.id.compareTo(a.id)`.
       - `createdOldest`: `a.createdAt.compareTo(b.createdAt)`, then `a.id.compareTo(b.id)`.
       - `beliefHighest`: `b.currentRating.compareTo(a.currentRating)`, tie-break newest first.
       - `beliefLowest`: `a.currentRating.compareTo(b.currentRating)`, tie-break newest first.
       - `priorityHighest`: `high(2) > medium(1) > low(0)`, `null` always last, tie-break newest first.
       - `priorityLowest`: `low(0) < medium(1) < high(2)`, `null` always last, tie-break newest first.
   - *Alternative considered*: Parameterizing SQL `ORDER BY` / `LIKE` in `ThoughtsDao`. Rejected because the personal thought list is small, in-memory filtering/sorting is instantaneous, avoids SQL `LIKE` escaping edge cases, stays reactively live when rescoring/editing, and requires zero DAO or migration changes.

2. **Session-only Riverpod state (`lib/features/thoughts/providers/thought_providers.dart`)**
   - Add a `NotifierProvider<ThoughtListQueryNotifier, ThoughtListQueryState>` holding `query` (default `''`) and `sort` (default `ThoughtSort.priorityHighest`).
   - Add a derived provider `visibleThoughtsProvider` (or compute in `ThoughtsScreen` via `ref.watch(thoughtsProvider)` + `ref.watch(thoughtListQueryProvider)`) so any DB write (capture, edit, rescore, delete) or query/sort change updates the list immediately while preserving state across tab switches and detail navigation.

3. **Pill search bar replacing the `AppBar` (`lib/features/thoughts/widgets/thought_search_bar.dart`)**
   - Render `ThoughtSearchBar` at the top of `ThoughtsScreen`'s `SafeArea` body (no `AppBar`), padded horizontally by `Spacing.lg` and vertically by `Spacing.sm`.
   - Styled as a rounded pill (`BorderRadius.circular(999)`, `height >= 52`, `color: colorScheme.surfaceContainerHigh`) using only `lib/theme/` color scheme tokens:
     - Leading: `Icons.search` (`onSurfaceVariant`)
     - Middle: `Expanded(child: TextField(...))` with `hintText: 'Search'`, `border: InputBorder.none`, syncing with `thoughtListQueryProvider`
     - Trailing: conditional `IconButton` (`Icons.close`, tooltip `'Clear search'`, 48x48) when query is non-empty, followed by the sort `IconButton` (`Icons.swap_vert`, tooltip `'Sort thoughts'`, 48x48).
   - Keep the search bar visible at the top even when no thoughts exist yet so the Thoughts area has consistent chrome without a jarring layout jump on first capture.

4. **Two-level right-aligned sort dropdown (`lib/features/thoughts/widgets/thought_sort_menu.dart`)**
   - Standard `PopupMenuButton` closes on every item tap and cannot switch between Level 1 and Level 2 in place.
   - Instead, open a lightweight custom `PopupRoute` (or `showGeneralDialog` with transparent barrier + `Positioned` anchored under the sort button's `RenderBox` global rect, clamped inside screen padding) hosting a stateful `_SortMenuCard` (`Material` with `colorScheme.surfaceContainerLow`, `elevation: 3`, `BorderRadius.circular(12)`, width ~224dp):
     - **Level 1** (`_expandedCategory == null`): three 48dp-tall `InkWell` rows (`Created date`, `Belief rating`, `Priority`), each with a trailing `Icons.arrow_right` caret colored `colorScheme.primary` for the active category and `colorScheme.onSurfaceVariant` for inactive categories.
     - **Level 2** (`_expandedCategory != null`): a 48dp-tall back header row (`Icons.arrow_left` + muted category name, tapping returns to Level 1), followed by the two 48dp-tall radio rows (`Newest`/`Oldest` or `Highest`/`Lowest`) with a Material 3 radio indicator on the right (`Icons.radio_button_checked` in `primary` / `Icons.radio_button_unchecked` in `onSurfaceVariant` or `Radio`). Tapping a radio row pops the menu with the selected `ThoughtSort`.
   - *Alternative considered*: `MenuAnchor` with `SubmenuButton`. Rejected because `SubmenuButton` cascades sideways off-screen on narrow mobile widths, whereas the reference switches cleanly in place inside one compact card.

5. **Folder size & `ARCHITECTURE.md` compliance**
   - `lib/features/thoughts/widgets/` currently has 12 files (`belief_band_colors.dart`, `belief_gauge.dart`, `belief_rating_card.dart`, `delete_thought.dart`, `priority_flag.dart`, `priority_picker.dart`, `rating_history_sheet.dart`, `rating_picker.dart`, `rescore_dialog.dart`, `thought_form.dart`, `thought_form_body.dart`, `thought_quote_card.dart`, `thought_row.dart`). Adding `thought_search_bar.dart` and `thought_sort_menu.dart` keeps them cleanly co-located in `widgets/` (or under `widgets/thought_list/` if desired—keeping flat in `widgets/` matches all sibling widgets). No new packages, no `ARCHITECTURE.md` deviation.

## Risks / Trade-offs

- **Existing tests expecting `"Thoughts"` in an `AppBar` or newest-first default order** → Audit `thoughts_list_test.dart`, `thought_card_priority_test.dart`, `app_shell_test.dart`, `capture_thought_test.dart`, and `thought_detail_test.dart` and update assertions for the pill search bar and `Priority: Highest` default order (while keeping `ThoughtsDao.watchThoughts()` newest-first so DAO tests stay green).
- **Popup positioning near narrow screens or keyboard** → Compute anchor from the sort button's `RenderBox` global rect, right-align to the button's right edge with `Spacing.lg` screen margin, and dismiss keyboard focus when opening the sort menu so the dropdown never collides with the on-screen keyboard.
