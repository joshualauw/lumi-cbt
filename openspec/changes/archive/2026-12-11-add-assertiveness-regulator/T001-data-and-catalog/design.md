---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` for motivation and `ARCHITECTURE.md` for foundations. All existing supplements (`Coping kit`, `Things I like about me`, `People around me`) store their entries in the shared `supplement_items` table (`supplement`, `title`, `details`, `createdAt`, `updatedAt`) and register in `supplementCatalog`, from which `router.dart` automatically wires `openRoute`, `editRoute`, and the Supplements list card.

## Goals / Non-Goals

**Goals:**
- Define the `AssertivenessMode` enum (`passive`, `assertive`, `aggressive`) and pure-Dart helpers to group `SupplementItem`s by mode and clean/flatten edits for atomic saving.
- Add `SupplementItemsDao.replaceEntries` to atomically replace all items of a supplement with `(title, details)` pairs in order.
- Expose a Riverpod `StreamProvider` for the grouped assertiveness situations.
- Register `assertivenessRegulatorSupplement` in `supplementCatalog` (4th entry, after `peopleAroundMeSupplement`) with `Icons.tune`, hint, and intro-sheet copy.

**Non-Goals:**
- No Drift schema migration or backup format change (`BackupDao` already exports, imports, and deletes every row of `supplement_items`).
- No edits to `lib/app/router.dart` (routes are derived from `supplementCatalog`).
- No View/Edit screen UI yet (built in T002; T001 can wire placeholder or defer catalog registration to T002 — see Decisions).

## Decisions

- **Store mode in `SupplementItems.details` under `SupplementKeys.assertivenessRegulator` (`'assertiveness_regulator'`):**
  - *Why:* Matches `People around me` (which stores structured metadata in `details`) and avoids a Drift migration, backup format bump, or new table. `title` holds the situation text; `details` holds `'passive'`, `'assertive'`, or `'aggressive'`.
  - *Alternative considered:* Three separate supplement keys (`assertiveness_passive`, etc.). Rejected because atomic single-transaction save across all three sections is cleaner under one supplement key, and deleting/replacing everything for the supplement is one `WHERE supplement = ?` query.
- **Add `SupplementItemsDao.replaceEntries` alongside `replaceItems`:**
  - *Why:* `replaceItems` writes empty `details`. Adding `replaceEntries(String supplement, List<({String title, String details})> entries, {int? now})` preserves `replaceItems` for `Things I like about me` while giving Assertiveness regulator the same transactional all-or-nothing replace with stable insertion order (`newestFirst: false`).
- **Keep catalog registration in T002 (or wire screens in T002):**
  - *Why:* `SupplementInfo` requires `openBuilder` and `editBuilder`. T001 lands the key, pure-Dart logic (`lib/features/supplements/logic/assertiveness_regulator.dart`), DAO method, and Riverpod provider; T002 builds the two screens and appends `assertivenessRegulatorSupplement` to `supplementCatalog` so the app never has a dead route between tickets.

## Risks / Trade-offs

- [Unknown `details` value from a hand-edited backup] → `groupAssertivenessItems` ignores unrecognized mode keys instead of crashing, keeping valid entries readable.
