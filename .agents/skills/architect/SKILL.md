---
name: architect
description: Create or update ARCHITECTURE.md at the project root — libraries, project structure, storage, deployment, UI/design profile. Two modes, chosen by project state — existing codebase, infer from manifests, configs and code; new project, interview ("grill") the user and recommend defaults. Use when the user types /architect, or asks to define, document, plan or sanity-check a tech stack, libraries, folder structure, storage, deployment or UI foundations, even without saying "ARCHITECTURE.md".
---

# Architect

Write `./ARCHITECTURE.md` (always the project root, even if `docs/` exists). It is read often and
edited in small patches, so it must be **short, factual, and easy to patch**: tables, one
decision per row, stable headings. Never invent facts. Domain language
belongs in `GLOSSARY.md` and behavior in specs; link, do not restate.

## 1. Pick the mode

- **Existing**: source code or a manifest exists (`package.json`, `pyproject.toml`, `go.mod`,
  `pubspec.yaml`, a code-bearing `src/` or `app/`, ...).
- **New**: otherwise. READMEs, PDFs, notes and `GLOSSARY.md` are inputs, not code. Read them
  first and skip what they already answer.

If unclear, say what you found and ask. If `ARCHITECTURE.md` exists, update it in place and keep
wording that is still true.

## 2a. Existing mode — infer

- **Capabilities (Libraries, Storage, Deployment, UI)**: manifest, lockfile, config files
  (`tsconfig`, `babel`, `eslint`, `metro`, `vite`...), schema/ORM/migrations, CI/`Dockerfile`/release
  scripts, and theme/UI tokens. Group by capability under `## Capabilities` (`Library`, `Docs`,
  `Why`, and `Strategy` for multi-part rules like storage, deployment, testing, or UI). Give a reason
  only when code or docs state one. In `Docs`, record the MCP/Agent Tool name (e.g., `flutter_mcp`)
  or official docs URL if known, else `TBD`. None found for deployment: write "Not defined", never
  guess.
- **Structure**: top two levels of the source tree, each folder's purpose, rules the code follows
  (routing folders, test locations, naming).

Stated decisions in README, `CLAUDE.md`/`AGENTS.md`, docs or specs outrank inference. Mark
unconfirmed items `Inferred` or `TBD`. Summarize findings, then ask only about gaps using
`references/grilling-templates.md`.

## 2b. New mode — grill

Run the interview in `references/grilling-templates.md`:

- One theme at a time; 3–5 questions max per turn.
- Give a recommended default with a one-line reason for each question, so "yes" is enough.
  Prefer low-config, widely documented choices. Explain unfamiliar concepts briefly.
- "You decide" is allowed: decide and mark `Decided by Claude`.
- Resolve conflicting answers (e.g. offline-first with a server-only database) before moving on.

## 3. Write

Fill `assets/ARCHITECTURE.template.md`. Drop sections that do not apply; keep the order and headings.

- Every capability gets `Library`, `Docs`, `Why`, and an optional `Strategy` block for
  multi-part technical rules. `Docs` holds either an MCP/Agent Tool name (e.g., `flutter_mcp`) or
  a direct documentation URL (`TBD` if unknown). Keep each bullet to one concise line.
- Facts and decisions only; open items go under Open.
- Ideas the user wants to talk about but has not committed to go under Future plans. They are
  non-binding: the user can discuss and reshape them freely, but they are not requirements, so
  never build, design around, or cite them as constraints. Do not invent entries; ask once
  whether there are any, and drop the section if there are none. A plan moves into the main
  sections only when the user says it is decided. Open is for undecided items that block a
  decision now; Future plans is for ideas that can wait.
- At most one sentence of domain context.
- **Stay domain-free.** Never name features, screens, entities or domain terms (no "diary",
  "thoughts", "exercises"...), not in rows, examples, paths or reasons. Write generically: "one
  folder per feature", "a feature's screens". Cross-cutting capabilities (backup, sync, auth,
  export) may be named as capabilities, never by the domain data they hold.

## 4. Remind

List foundations still missing that this project will likely need (testing, state management,
navigation, error handling, privacy/security, observability, CI/CD). Only relevant ones; offer
the most pressing next.

## Updating an existing ARCHITECTURE.md

Do not rewrite. When updating from design notes or a diff, inspect only what changed instead of
re-auditing the whole repo. A new or changed feature is not an architecture change: extract only
cross-cutting technical changes (libraries, `Docs` links/MCP tools, structure rules, storage/migration patterns,
deployment, UI foundations, or cross-cutting capabilities) — never add feature folders,
feature-specific tables, or domain names. If a change is purely domain, say "no architecture
change" and stop. Also flag existing rows that name domain concepts for generic rewording, and
check `## Open` / `## Future plans` for any `TBD`/`Open` rows settled by the change. Show a table
(Section | Row | Change | Why) and **wait for the user's confirmation before writing anything**.
After confirmation, patch only those rows, keep existing wording elsewhere, and add nothing
speculative. The file is crucial and must stay short.

## 5. Hand off

State the file path, the mode used, and what remains `TBD`. Offer to link it from `AGENTS.md` /
`CLAUDE.md` (do not edit unasked). If `GLOSSARY.md` is missing, offer `/domain-expert`.
