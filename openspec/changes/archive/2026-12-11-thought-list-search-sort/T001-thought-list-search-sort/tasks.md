# Tasks

## 1. Pure-Dart search/sort logic and session state

- [x] 1.1 [feat] Create `lib/features/thoughts/logic/thought_list_query.dart` (`ThoughtSortCategory`, `ThoughtSort`, labels, and `applyThoughtListQuery` supporting case-insensitive substring matching on both `situation` and `anxiousThought`, plus sorting by Created date Newest/Oldest, Belief rating Highest/Lowest, and Priority Highest/Lowest with newest-first tie-breaking and legacy `priority == null` always last) and add session-only `thoughtListQueryProvider` (default `ThoughtSort.priorityHighest`) to `lib/features/thoughts/providers/thought_providers.dart` — verify `flutter analyze lib/features/thoughts/logic lib/features/thoughts/providers` is clean
- [x] 1.2 [test] Add `test/features/thoughts/logic/thought_list_query_test.dart` covering all six sort options, tie-breakers, legacy null-priority ordering, case-insensitive matching on anxious thought and situation, whitespace trimming, and combined search + sort — verify `flutter test test/features/thoughts/logic/thought_list_query_test.dart` passes (covers TL-002, TL-062, TL-063, TL-064, TL-071, TL-072, TL-073, TL-075, TL-078)

## 2. Pill search bar, two-level sort dropdown, and ThoughtsScreen integration

- [x] 2.1 [feat] Create `lib/features/thoughts/widgets/thought_search_bar.dart` matching mockup frames `f1`, `f4`, and `f5` (rounded pill search bar with leading `Icons.search`, `"Search"` `TextField`, conditional clear `Icons.close` button >= 48x48, trailing `Icons.swap_vert` sort button >= 48x48, no hamburger or ellipsis) and `lib/features/thoughts/widgets/thought_sort_menu.dart` matching mockup frames `f2` and `f3` (right-aligned two-level popup card with Level 1 categories + highlighted active caret, and Level 2 back header + radio options) using only `lib/theme/` tokens — verify `flutter analyze lib/features/thoughts/widgets` is clean
- [x] 2.2 [feat] Update `lib/features/thoughts/screens/thoughts_screen.dart` matching mockup frames `f1`, `f4`, and `f5`: remove the `"Thoughts"` `AppBar`, place `ThoughtSearchBar` at the top of the `SafeArea` column, wire live `applyThoughtListQuery` over `thoughtsProvider` and `thoughtListQueryProvider`, and show `"No thoughts match your search."` when saved thoughts exist but none match the query (keeping the first-capture empty message when no thoughts are saved) — verify `flutter analyze lib/features/thoughts` is clean
- [x] 2.3 [test] Add `test/features/thoughts/screens/thoughts_search_sort_test.dart` and update `test/features/thoughts/screens/thoughts_list_test.dart`, `test/features/thoughts/screens/thought_card_priority_test.dart`, and `test/app/app_shell_test.dart` to cover the pill search bar replacing the AppBar, live search on anxious thought and situation, clear button, no-matches state, 48dp touch targets, two-level sort dropdown (Level 1 categories, active caret, Level 2 expand/back/radio, all six sorts), default Priority Highest order, session persistence across tab/detail navigation, and live re-sort on rescore — verify `flutter test test/features/thoughts test/app/app_shell_test.dart` passes (covers TL-001, TL-002, TL-012, TL-013, TL-046, TL-061, TL-062, TL-063, TL-064, TL-065, TL-066, TL-067, TL-068, TL-069, TL-070, TL-071, TL-072, TL-073, TL-074, TL-075, TL-076, TL-077, TL-078)

## 3. Cleanup and full verification

- [x] 3.1 [refactor] Delete the throwaway mockup script `test/mockups/thought-list-search-sort_mockup.dart` (keeping `openspec/changes/thought-list-search-sort/mockup.html` and `frames/*.png`) and confirm `test/theme/` guard tests pass with zero hard-coded colors
- [x] 3.2 [test] Run `flutter analyze` and the full `flutter test` suite to confirm zero regressions across the app (covers TL-061, TL-068, TL-078)

## Workflow follow-up

- At archive time, update the `## Purpose` in `openspec/specs/thought-list/spec.md` to reflect Priority Highest default ordering and search/sort support.
- No `GLOSSARY.md` or `ARCHITECTURE.md` changes are needed at archive.
