---
status: done
depends_on: [T003]
---

# Design

## Context

Delete everything's confirmation, the Settings tile and the glossary still say "coping methods", written when the Coping kit was the only supplement. The backup and the wipe already cover every row of `supplement_items`, so the Things I like lines go with them. See the specs `delete-everything`, `settings` and `data-backup`.

## Goals / Non-Goals

**Goals:**
- The text says supplements, and tests prove the lines are in a backup round trip and are wiped.

**Non-Goals:**
- No change to the backup format or to how the wipe works.

## Decisions

- **Text**: the confirmation message becomes "All thoughts, ratings, exercises and supplements will be deleted. This cannot be undone." and the tile "Delete all thoughts, ratings, exercises and supplements".
- **Checks**: tests add Things I like lines next to coping methods: Delete everything empties both and each supplement shows its empty message (DV-010, DV-011), and an export, wipe and import returns the lines in order (DB-009, DB-032).
- **No deviation from ARCHITECTURE.md.** The glossary's Backup and Delete everything terms are updated at archive, as the proposal lists.

## Risks / Trade-offs

- [Existing tests assert the old wording] → Updated in this ticket (SE-004, DV-002).
