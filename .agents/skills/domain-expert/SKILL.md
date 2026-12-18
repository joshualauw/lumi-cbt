---
name: domain-expert
description: Create or update GLOSSARY.md at the project root — the shared domain language (purpose, why, target users, core features, terms). Two modes, chosen by project state — existing codebase, infer from code and docs; new project, interview ("grill") the user with question templates. Use when the user types /domain-expert, or asks to define, document or align on what the project is, who it is for, its features or its terminology, even without saying "glossary".
---

# Domain Expert

Write `./GLOSSARY.md` (always the project root, even if `docs/` exists). It is read often and
edited in small patches, so it must be **short, factual, and easy to patch**: tables, one fact
per row, stable headings. Never invent facts. Keep tech out
(that is `ARCHITECTURE.md`) and behavior rules out (that is specs).

## 1. Pick the mode

- **Existing**: source code or a manifest exists (`package.json`, `pyproject.toml`, `go.mod`,
  `pubspec.yaml`, a code-bearing `src/` or `app/`, ...).
- **New**: otherwise. READMEs, PDFs and notes are inputs to the interview, not code. Read them
  first and skip what they already answer.

If unclear, say what you found and ask. If `GLOSSARY.md` exists, update it in place and keep
wording that is still true.

## 2a. Existing mode — infer

Domain lives in names. Read for vocabulary and intent:

- **Purpose, users**: README, `CLAUDE.md`/`AGENTS.md`, `docs/`, specs, store/landing copy.
- **Features**: routes, screens, commands, endpoints, feature folders, test and spec titles.
- **Terms**: entity/table names, enums, types, UI strings, error messages. Words that recur
  across layers are the real vocabulary.

Mark unconfirmed items `Inferred` or `TBD`. Summarize findings, then ask only about gaps using
`references/grilling-templates.md`. Always confirm Purpose and Why; code rarely records motivation.

## 2b. New mode — grill

Run the interview in `references/grilling-templates.md`:

- One theme at a time; 3–5 questions max per turn.
- Push for specifics. "Help people be healthier" is not a purpose: ask who, in what situation,
  what changes for them.
- When the user is stuck, draft an answer from what they said and let them edit it.
- Use the user's own words for terms. Two words, one meaning: pick one canonical term and list
  the other under Avoid.
- "You decide" is allowed: decide and mark `Decided by Claude`.
- Resolve contradictions between answers before moving on.

## 3. Write

Fill `assets/GLOSSARY.template.md`. Drop sections that do not apply; keep the order and headings.

Future plans holds ideas the user wants to talk about but has not committed to. They are
non-binding: the user can discuss and reshape them freely, but they are not requirements, so
never build, specify, or add terms for them. Do not invent entries; ask once whether there are
any, and drop the section if there are none. A plan moves into the main sections only when the
user says it is decided. Open is for questions that block a decision now; Future plans is for
ideas that can wait.

- Plain language, written for a newcomer. Never define a term with another undefined term.
- Purpose and Why: one to three sentences each. Features: one line each. Terms: one row each,
  alphabetical.
- Link to specs for behavior instead of restating it.
- Unresolved items go under Open, not into the body.

## Updating an existing GLOSSARY.md

Do not rewrite. When updating from a feature summary, PR, or specs, extract the delta from those
inputs instead of re-auditing the whole repo. Keep `Terms` alphabetical, preserve existing
`Avoid` aliases, and never copy behavioral rules or scenarios from specs (one-line summary or link
only). Check `## Open` and `## Future plans` and propose removing or promoting any rows settled by
the change. Show a table (Section | Row | Change | Why) and **wait for the user's confirmation
before writing anything**. After confirmation, patch only those rows, keep existing wording
elsewhere, and add nothing speculative. The file is crucial and must stay short.

## 4. Hand off

State the file path, the mode used, and what remains `TBD`. Offer to link it from `AGENTS.md` /
`CLAUDE.md` (do not edit unasked). If `ARCHITECTURE.md` is missing, offer `/architect`.
