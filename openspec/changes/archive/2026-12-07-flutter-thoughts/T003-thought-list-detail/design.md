---
status: done
depends_on: [T001, T002]
---

# Design

## Context

After T001 and T002 the data layer, forms and routes exist, but the Thoughts area is still the placeholder from `flutter-foundation` and nothing opens a detail. The Expo screens (`thoughts-screen`, `thought-row`, `thought-detail-screen`) are the reference. The scenarios covered here are TL-001 to TL-010 and TC-012, TC-013 from the `thought-list` and `thought-capture` specs. `test/app/app_shell_test.dart` currently overrides only `databaseReadyProvider`; once Thoughts reads the database it needs a database too. See `proposal.md`.

## Goals / Non-Goals

**Goals:**
- A Thoughts area that lists, shows its empty state, offers New thought, and opens a detail.
- A detail with the four fields, Edit, and a delete that asks first.

**Non-Goals:**
- No search, filters or grouping.
- No Rescore or attempts on the detail (they come with exercises).

## Decisions

- **`ThoughtsScreen`** replaces the placeholder: an app bar titled "Thoughts", a list of `ThoughtRow`s from `thoughtsProvider`, and a Material 3 floating action button showing only a plus icon, with the tooltip "New thought" as its accessible name, shown in both the empty and non-empty states (TL-007, TL-008). Alternatives: a header button as in Expo, rejected because the FAB is the Material 3 pattern for a screen's main action and keeps the thumb zone free; an extended FAB with a "New thought" label (the first version), dropped after trying it on the device for a cleaner list. Opening a row uses `push('/thoughts/:id')`.
- **`ThoughtRow`** is a `Card`-style tappable tile (at least 48dp): the anxious thought as `Text` with `maxLines: 2` and ellipsis (TL-003), the situation on one line, the short date, and the current rating in a circular badge. Its semantics label reads the thought, the situation and "Rating N", as in the Expo row.
- **Empty state** is a centered short message ("No thoughts yet. When one comes up, tap the + button and write it down.") shown in place of the list when there are no thoughts (TL-005, TL-006).
- **Loading and error** for `thoughtsProvider`: a progress indicator while loading and a short message on error, using the same wording style as `DatabaseGate`.
- **`ThoughtDetailScreen`** at top-level route `/thoughts/:id`: back arrow in the app bar, the four labelled values (situation, anxious thought, belief rating "N / 10", captured full date), and Edit and Delete buttons. Edit uses `push('/thoughts/:id/edit')`.
- **Delete** shows an `AlertDialog` ("Delete this thought?", "Its ratings are deleted too. This cannot be undone.", Cancel and Delete). Confirm calls the DAO; the detail watches `thoughtProvider`, sees null and leaves, so the list is shown again without extra navigation code (TC-012, TC-013). Same "leave when the thought is gone" rule covers an unknown id.
- **Existing shell tests:** `app_shell_test.dart` overrides `databaseProvider` with an in-memory database (and keeps the ready override) so the real Thoughts screen builds. The AN scenarios it covers are unchanged.
- **Tests:** widget tests use the same in-memory database approach as T002. A short helper that pumps the app with a database and a few seeded thoughts lives next to the tests that use it.

## Risks / Trade-offs

- [The FAB can cover the last list row] → the list has bottom padding larger than the FAB height.
- [Seeding thoughts with different timestamps for ordering tests] → the helper takes explicit `createdAt` values, so no test waits on the clock.
- [Row text with a very long unbroken word] → ellipsis on the two-line limit; checked by a test with long text (TL-003).
- [`StatefulShellRoute` keeps the Thoughts list alive while a top-level route is open] → harmless; the list is a stream and always current.
