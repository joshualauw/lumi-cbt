---
status: done
depends_on: [T001, T002]
---

# Design

## Context

The Thoughts tab renders a placeholder screen (`src/features/thoughts/screens/thoughts-screen.tsx`). T001 provides data access and `useDb()`, T002 provides the capture and edit routes. Behavior is in `thought-list` (TL-001 to TL-010), `thought-capture` delete (TC-012 to TC-014) and the modified `app-navigation` requirement (AN-008).

## Goals / Non-Goals

**Goals:**
- Replace the placeholder with the list, the empty state and the New thought button.
- A detail screen with Edit and Delete.
- Delete with confirmation.
- Keep the navigation tests passing now that the Thoughts screen reads the database.

**Non-Goals:**
- No search, sort or filter controls; the list is always newest first.
- No Rescore or attempts on the detail screen.

## Decisions

- **List** (`screens/thoughts-screen.tsx`, `components/thought-row.tsx`): a header row holding the title and the New thought button, then a `FlatList` of rows. The button is always shown (TL-007, TL-008). With no thoughts, the list area shows the empty message instead (TL-005, TL-006).
- **Row:** anxious thought limited to two lines, situation to one, then a short date (day and month) and a rating badge showing the current rating. The whole row is a 48dp-minimum pressable with an accessibility label. The newest-first order and the current rating come from the T001 queries.
- **Detail** is a route `src/app/thoughts/[id].tsx` rendering `screens/thought-detail-screen.tsx`: situation, anxious thought, current rating, full date, and Edit and Delete actions. It reads through a `useThought(id)` hook; a missing id (for example right after a delete) shows nothing and returns to the list.
- **Delete** uses the system `Alert` with Cancel and a destructive Delete button (TC-012, TC-013). On confirm it deletes, calls `notifyChanged()` and returns to the list.
- **Navigation tests:** the Thoughts route now needs a database, so the tests wrap the tab layout in a `DatabaseProvider` backed by the in-memory test database from T001. AN-007 is removed (its code is retired, not reused) and AN-008 keeps the Exercises placeholder check.
- **Tests** use React Native Testing Library with `renderRouter`; `Alert.alert` is spied on and its Delete button handler is called to confirm.

## Risks / Trade-offs

- [Deleting while the detail is open can render an empty screen for a moment] → the detail returns to the list as soon as the thought is gone.
- [`Alert` is a native dialog and not part of the rendered tree] → tests drive it through the spy instead of the screen.
