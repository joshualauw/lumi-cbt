---
status: done
depends_on: []
---

# Design

## Context

`Things I like about me` currently uses `SupplementKeys.thingsILike` (`'things_i_like'`) in the Drift `supplement_items` table, storing only `title` and capping the edit screen at `thingsILikeMax = 10`. Meanwhile, `Assertiveness regulator` already implements the exact three-section, unlimited `LineListField` view/edit pattern using `SupplementItemsDao.replaceEntries` with `details` holding the section storage key.

## Goals / Non-Goals

**Goals:**
- Remake `Things I like about me` into `Knowing yourself` with three unlimited sections (`Good`, `Neutral`, `Bad`) in fixed order.
- Remove numbered circles, `n of 10` counter, and the 10-item cap so the view and edit screens match Lumi's other supplements.
- Preserve 100% backward compatibility with existing local `things_i_like` rows and older JSON backups by defaulting uncategorized items to `Good`.

**Non-Goals:**
- Renaming `SupplementKeys.thingsILike` (`'things_i_like'`) or bumping backup `formatVersion`.
- Running a destructive SQLite migration to rewrite existing rows on disk.

## Decisions

1. **Storage key and legacy fallback (`<feature>/legacy/`):**
   Keep `SupplementKeys.thingsILike` (`'things_i_like'`) untouched and store the section key (`'good'`, `'neutral'`, `'bad'`) in `SupplementItem.details`, written atomically via `SupplementItemsDao.replaceEntries`. Place the read-time fallback helper that maps empty or unrecognized `details` to `KnowingYourselfCategory.good` in `lib/features/supplements/legacy/knowing_yourself_legacy.dart`, following `ARCHITECTURE.md`'s `<feature>/legacy/` rule.
   *Alternative rejected:* Adding a Drift migration to backfill `details = 'good'` on existing rows—unnecessary because old JSON backups can still contain empty `details`, so a read-time fallback is required regardless.

2. **UI layout and shared widgets:**
   Follow `AssertivenessRegulatorScreen` and `AssertivenessRegulatorEditScreen`:
   - View screen: `wrappingTitleAppBar` with `Knowing yourself`, `SupplementInfoButton`, and `EditIconButton` (`Edit knowing yourself`). When empty, show empty state + `Start writing`; when non-empty, show `Good`, `Neutral`, `Bad` headings with plain `Card.outlined` items (no numbers or counter) and muted `None written yet` for empty sections.
   - Edit screen: `wrappingTitleAppBar` with `Edit knowing yourself`, three `LineListField` sections with no `maxItems` cap, and a full-width `Save` button.

3. **Catalog and route stability:**
   Update `thingsILikeSupplement` in `lib/features/supplements/widgets/supplement_catalog.dart` to `name: 'Knowing yourself'`, `icon: Icons.person_outline`, `hint: 'Things you know about yourself: good, neutral, and bad'`, and updated `about` / `holds` copy, while keeping `slug: 'things-i-like'` so existing route paths stay stable.

4. **Architecture deviations:**
   None. Reuses existing Drift schema, `SupplementItemsDao.replaceEntries`, `LineListField`, and `<feature>/legacy/`.

## Risks / Trade-offs

- **Old backup imported after remake:** Handled by `knowing_yourself_legacy.dart` defaulting empty/unknown `details` to `Good` on read, preserving item order.
