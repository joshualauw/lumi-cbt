# Proposal

## Why

The user notices clear situational patterns where they shrink (act passive), shine (act assertive), or push too hard (act aggressive). Adding **Assertiveness regulator** (borrowed from page 34 of *CBT Toolbox for Children & Adolescents* and simplified to three situation lists) gives them a standalone living self-map in Supplements to track these patterns and share them with their therapist.

## What Changes

- Add the **Assertiveness regulator** supplement to the Supplements list (4th card, after *People around me*) with an icon, one-line hint, and an info-icon intro sheet.
- Add a read-only **Assertiveness regulator** view screen showing three sections in fixed order (`I'm more passive in situations where`, `I'm more assertive in situations where`, `I'm more aggressive in situations where`), keeping empty sections visible with a muted `"None written yet"` note when at least one section has items, and showing a single empty state with a `Start writing` button when all three are empty.
- Add a separate **Edit assertiveness regulator** screen (opened via the app bar pencil icon or `Start writing`) with three unlimited dynamic text lists (add/remove lines per section) and a full-width `Save` button that trims entries, drops blanks, and replaces the saved items in one transaction.
- Store entries in the existing `supplement_items` table (`supplement = 'assertiveness_regulator'`, `title = situation`, `details = mode`), so Backup export/import and Delete everything cover it automatically with no database migration.

## Capabilities

### New Capabilities
- `assertiveness-regulator`: Standalone supplement with read-only view mode and separate edit mode for unlimited lists of situations where the user tends to be passive, assertive, or aggressive.

### Modified Capabilities
- `supplement-list`: List **Assertiveness regulator** as the fourth card after *People around me*.
- `intro-sheet`: Add an info icon and intro sheet to the **Assertiveness regulator** view screen (and exclude it from the edit screen).

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | data-and-catalog | — | Supplement key, mode/cleaning logic, `SupplementItemsDao.replaceEntries`, Riverpod provider, catalog/intro-sheet entry, and router wiring |
| T002 | view-and-edit-screens | T001 | Read-only view screen, separate edit screen with three unlimited line lists, and full widget/accessibility/backup tests |

## Impact

- **Users & features (GLOSSARY.md):** Affects **Me (the user)** and **Therapist**, under **Supplements** (and automatically **Backup** and **Delete everything** via `supplement_items`).
- **Out of scope:** The book's separate nonverbal-cues and individuals sub-fields, tying assertiveness entries to specific thoughts, per-list item caps, and reordering by drag-and-drop.
- **Code:** `lib/db/daos/supplement_items_dao.dart`, `lib/features/supplements/` (`logic/`, `providers/`, `screens/`, `widgets/supplement_catalog.dart`), `lib/app/router.dart` (if supplement routes are not already auto-derived from `supplementCatalog`), and corresponding tests under `test/`. No Drift schema migration or backup format change.
- **Foundation docs:** `GLOSSARY.md` will change at archive (add *Assertiveness regulator* to Starter supplements / Supplements feature). `ARCHITECTURE.md` will not change (no new library, structure rule, storage change, or cross-cutting capability).
- **UI:** Yes — a Flutter-rendered `mockup.html` board is expected.
