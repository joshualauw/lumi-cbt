# Proposal

## Why

"Things I like about me" (adapted from the book's 25-line worksheet and capped at 10) feels like forced positivity and leaves no room for neutral or difficult traits. Remaking it into **Knowing yourself** with **Good**, **Neutral**, and **Bad** sections and no item limit turns it into an honest, living self-awareness supplement.

## What Changes

- Remake **Things I like about me** in place as **Knowing yourself**, keeping `SupplementKeys.thingsILike` (`'things_i_like'`) so existing local data and JSON backups remain compatible without a schema or backup `formatVersion` bump.
- Replace the single 10-line list with three unlimited sections in fixed order: **Good**, **Neutral**, and **Bad**.
- Remove the 10-item cap, `n of 10` counter, and numbered circles; display plain read-only cards per section (with muted `None written yet` for empty sections when at least one section has entries), matching `Assertiveness regulator` and other supplements.
- Treat any saved `'things_i_like'` item with empty or unrecognized `details` (existing rows or older backups) as belonging to **Good** by default.
- Update the Supplements list card, intro sheet, data backup, and delete-everything references from "Things I like about me" to "Knowing yourself".

## Capabilities

### New Capabilities
- `knowing-yourself`: Replaces the retired `things-i-like` spec with Good, Neutral, and Bad unlimited lists, plain cards without numbers or counter, and legacy items defaulting to Good.

### Modified Capabilities
- `supplement-list`: Update the second supplement card from Things I like about me to Knowing yourself with an updated hint.
- `intro-sheet`: Update the info icon name, sheet title, and "You will keep" lines for Knowing yourself (and keep the edit screen excluded).
- `data-backup`: Preserve Knowing yourself entries across Good, Neutral, and Bad on export/import, and default legacy uncategorized `things_i_like` backup items to Good.
- `delete-everything`: Update the cleared-supplement scenario reference from Things I like about me to Knowing yourself.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | knowing-yourself-supplement | — | Remake Things I like about me into Knowing yourself across logic, providers, view/edit screens, catalog, and tests |
| T002 | rename-files-and-symbols | T001 | Rename remaining `things_i_like` / `ThingsILike` files, symbols, and route slug to `knowing_yourself` / `KnowingYourself` while keeping persisted `'things_i_like'` key |

## Impact

- **Affected `GLOSSARY.md` features**: Supplements table (`Things I like about me` replaced by `Knowing yourself`: unlimited lists of things the user knows about themselves grouped as Good, Neutral, and Bad, read back on a view screen and changed on a separate edit screen).
- **Out of scope**: Changing the persisted `'things_i_like'` storage/backup key value, bumping backup `formatVersion`, or running a destructive DB migration (read-time defaulting to Good handles both existing rows and older backups).
- **Affected code/data areas**: `lib/features/supplements/` (logic, providers, screens, catalog), `test/` supplement and backup tests.
- **UI**: yes
