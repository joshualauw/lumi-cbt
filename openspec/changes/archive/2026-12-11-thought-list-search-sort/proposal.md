# Proposal

## Why

As the user's thought list grows over the course of therapy, scrolling a fixed chronological list makes it hard to find a specific thought or focus on the highest-priority and highest-belief thoughts first. Adding live search and a compact sort menu keeps the Thoughts area usable at scale while keeping the screen uncluttered.

## What Changes

- **Replace the `"Thoughts"` app bar with a pill search bar** at the top of the Thoughts area:
  - Leading search icon (no hamburger menu), `"Search"` text input, optional clear (`X`) button when the query is non-empty, and a trailing swap-arrows (`↑↓`) sort button (no ellipsis menu).
  - Live, case-insensitive substring search matching wording in **both** the anxious thought and the situation.
  - When saved thoughts exist but none match the current query, show a quiet `"No thoughts match your search."` message instead of the first-capture empty message.
- **Add a two-level sort dropdown anchored to the sort button**:
  - Level 1 lists three sort categories with trailing carets (`Created date`, `Belief rating`, `Priority`), highlighting the active category's caret.
  - Selecting a category expands in place to a back header (`< Category`) and two radio options:
    - `Created date`: `Newest`, `Oldest`
    - `Belief rating`: `Highest`, `Lowest`
    - `Priority`: `Highest`, `Lowest`
  - **BREAKING**: Change the default session sort order from newest-first to **`Priority: Highest`** (High, Medium, Low, then legacy thoughts with no priority), breaking ties by newest first (`createdAt` descending).
  - Keep sort selection **session-only** (in memory across tab switches and detail navigation; resets to `Priority: Highest` on app restart).
- **Remove the old `List order ignores priority` requirement** from `thought-list`, replacing it with configurable sorting and live search.

## Capabilities

### New Capabilities

_(none)_

### Modified Capabilities

- `thought-list`: replace the `"Thoughts"` app bar with a pill search-and-sort bar; default list order to `Priority: Highest` (ties newest first); add live search across anxious thought and situation with a no-matches state; add two-level sort dropdown for `Created date` (`Newest`/`Oldest`), `Belief rating` (`Highest`/`Lowest`), and `Priority` (`Highest`/`Lowest`); remove the restriction against sorting by priority.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | thought-list-search-sort | — | Add pure-Dart thought search/sort logic and session Riverpod state, build the pill search bar and two-level sort dropdown replacing the Thoughts app bar, wire live filtering/sorting in `ThoughtsScreen`, and add/update unit and widget tests |

## Impact

- **Users and features** (`GLOSSARY.md`): Me and Therapist; enhances the Thoughts list (`Thought capture` / `Priority` / `Belief rating` / `Created at`) with search and sort. No other feature is affected.
- **Out of scope**: persisting sort preference across app restarts (`app_settings`), filtering by priority or belief band chips, searching inside exercise answers or exposures, or changing database schema / Backup format.
- **Code**: `lib/features/thoughts/logic/` (new pure-Dart `thought_list_query.dart` for sort enum, comparator, and search filter), `lib/features/thoughts/providers/thought_providers.dart` (session sort/query state + derived filtered/sorted provider), `lib/features/thoughts/widgets/` (new `thought_search_bar.dart` and `thought_sort_menu.dart`), `lib/features/thoughts/screens/thoughts_screen.dart`, plus matching unit and widget tests under `test/features/thoughts/` and `test/app/`.
- **Data**: no database schema change, no migration, no change to Backup export/import.
- **GLOSSARY.md**: no change needed (uses existing canonical terms: Thought, Situation, Anxious thought, Belief rating, Priority, Created at).
- **UI**: yes, so `mockup.html` is expected. It covers the pill search bar replacing the app bar (default list, active search with clear button + no-matches state, two-level sort dropdown Level 1 & Level 2), plus one **preview-only alternative frame** (no spec) showing the search bar below a `"Thoughts"` app bar for visual comparison.
