---
status: done
depends_on: [T001]
---

# Design

## Context

See `proposal.md` and `specs/assertiveness-regulator/spec.md`, `specs/supplement-list/spec.md`, and `specs/intro-sheet/spec.md`. T001 provides `AssertivenessMode`, `AssertivenessEntries`, `SupplementItemsDao.replaceEntries`, and `assertivenessRegulatorProvider`. Existing widgets `wrappingTitleAppBar`, `SupplementInfoButton`, `EditIconButton`, and `LineListField` already establish the visual and accessibility conventions used by `Things I like about me`.

## Goals / Non-Goals

**Goals:**
- Build read-only `AssertivenessRegulatorScreen` (empty state + 3-section view with muted `"None written yet"` for empty sections).
- Build `AssertivenessRegulatorEditScreen` reusing `LineListField` (`maxItems: null`) for each of the three sections and a full-width `Save` button.
- Register `assertivenessRegulatorSupplement` in `supplementCatalog` so the 4th card, intro sheet, and routes work end-to-end.
- Cover all `AR-*`, `SL-019..021`, and `IS-028..030` scenarios in widget and integration tests.

**Non-Goals:**
- No item cap or counter per list.
- No drag-to-reorder or inline editing on the view screen.

## Decisions

- **Reuse `LineListField` with `maxItems: null` three times on `AssertivenessRegulatorEditScreen`:**
  - *Why:* Matches `Things I like about me` and `Detective` clue lists verbatim, already meets 48dp touch targets and semantic labels (`Passive situation 1`, `Remove passive situation 1`, etc.), and starts empty sections with one blank field automatically.
  - *Alternative considered:* Separate tabbed or per-mode edit screens. Rejected because a single scrollable edit screen lets the user add or move thoughts across Passive, Assertive, and Aggressive in one save without extra navigation.
- **Keep the view screen read-only with outlined cards per item and muted `"None written yet"` for empty sections:**
  - *Why:* Mirrors `Things I like about me`'s `Card.outlined` look (without numbered circles, since these are open-ended situation lists rather than a 1–10 list), and keeps the 3-mode regulator structure visible even when only one or two modes have entries.
- **No info icon on the edit screen:**
  - *Why:* Consistent with `intro-sheet` (`IS-008`, `IS-029`) and `ThingsILikeEditScreen`.

## Risks / Trade-offs

- [Long edit screen when many items exist across 3 sections] → Wrap in `SingleChildScrollView` with `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag` and keep `Save` at the bottom, matching `ThingsILikeEditScreen` and `Detective`.
