---
name: code-review
description: >-
  Perform a high-level code review by comparing the current codebase against
  ARCHITECTURE.md and the latest documentation of its libraries. Identifies
  better library solutions, leaky abstractions or DRY opportunities, idiomatic
  conventions, and silent performance or memory bugs, triaged into High, Medium,
  and Low impact. Publishes a local markdown artifact outside the repository.
  Use when the user types /code-review or asks for a high-level architecture,
  library, abstraction, convention, or performance review.
---

# Code Review

Audit the codebase at a high level against `./ARCHITECTURE.md` and the latest
documentation for the libraries it specifies. Produce a **high-level, plain-English**
report triaged by impact and save it as a **local markdown artifact outside the
project repository**.

Do not edit source code, do not write the report inside the repository, and do
not turn findings into low-level implementation plans or line-by-line patches.

## 1. Read `ARCHITECTURE.md` and Verify MCP Plugins

1. Read `./ARCHITECTURE.md` first. Extract:
   - Each capability's **Library**, **Docs** (MCP servers/tools or official doc URLs), and **Strategy**.
   - **Structure** rules (folder layout, naming, test placement, legacy boundaries).
2. **Check MCP plugins:** If `ARCHITECTURE.md` names any MCP server/plugin under
   `Docs` (for example `context7_context7`, `flutter_dart-mcp-server`, etc.),
   verify that it is installed and available in your current environment. **If a
   required MCP plugin is missing, stop immediately and tell the user to install
   or enable it first** before continuing the review.
3. Read the project manifest (`pubspec.yaml`, `package.json`, `pyproject.toml`, etc.)
   and lockfile if needed to confirm the exact library versions in use.
4. If the user asked to review a specific feature, folder, or area, scope the code
   inspection to that target while still checking cross-cutting rules in `ARCHITECTURE.md`.

## 2. Check Latest Library Docs

For the libraries relevant to the review scope, consult the `Docs` sources listed
in `ARCHITECTURE.md` (using the named MCP doc/search tools or web search/doc URLs):

- Check whether newer APIs or features in the installed (or latest compatible)
  version replace older, verbose, or deprecated patterns in the codebase.
- Check official recommended patterns, folder/naming conventions, and known
  footguns (e.g., lifecycle leaks, unnecessary rebuilds/re-renders, unclosed
  streams/controllers, blocking calls, or missing disposal).

## 3. Inspect Codebase in Parallel & Reconcile

When reviewing a full codebase or multiple modules, **use parallelization /
subagents** (e.g., splitting by architectural layer such as DB/providers vs.
features/UI, or by feature group) to inspect files concurrently while you query
the latest library docs.

Evaluate the codebase against `ARCHITECTURE.md` and the latest docs through
these four lenses:

1. **Better Solutions:** Places using outdated, manual, or 2.0-style workarounds
   where the library's current version provides a cleaner, built-in, or safer feature.
2. **Better Abstractions (DRY & Boundaries):** Leaky abstractions, duplicated logic
   across features/modules that belongs in shared helpers, or responsibilities placed
   in the wrong layer (e.g., queries or business rules leaking into UI).
3. **Better Conventions:** Code or structure that fights the library's idiomatic
   style or `ARCHITECTURE.md` rules (folder structure, naming, state/query wiring,
   test conventions).
4. **Silent Bugs & Performance:** Subtle issues that compile and pass basic checks
   but degrade performance or cause leaks (e.g., memory leaks, undisposed resources,
   excessive rebuilds, N+1 or unindexed queries, missing cancellation).

### Final Reconciliation

Once all subagents report back, perform a **final reconciliation** before
writing the report:
- Deduplicate overlapping findings across subagents.
- Verify every finding against `ARCHITECTURE.md` and the latest library docs.
- Discard false positives or trivial nitpicks and merge related issues into clear,
  high-level themes.

## 4. Triage Findings

Assign every finding an impact level based on risk and codebase-wide effect:

- **High:** Silent bugs, memory leaks, noticeable performance degradation, data/state
  corruption risks, or structural violations that block scaling or break core conventions.
- **Medium:** Leaky abstractions, meaningful DRY violations, or outdated library
  patterns that add maintenance friction or moderate overhead.
- **Low:** Minor convention mismatches, small cleanups, or nice-to-have idiomatic
  improvements with limited blast radius.

## 5. Write the Artifact (Outside the Repository)

Fill `assets/CODE_REVIEW.template.md` strictly so the output format is always
predictable:

- Write in **high-level, plain English**.
- For each finding, state **Where** it was found (files/folders/capability) and
  use concise bullet points for **Problem**, **Solution**, and **Impact**.
- Keep explanations conceptual and directional—do not write full refactored code
  or step-by-step task breakdowns.
- **Save location:** Publish the markdown file to your local computer **outside**
  the codebase:
  - When running with an agent artifact directory, save it there as an artifact
    (e.g., `<appDataDir>/brain/<conversation-id>/CODE_REVIEW.md`).
  - Otherwise, save it to a user-local directory outside the repo (e.g.,
    `~/.local/share/code-reviews/<project>-<YYYY-MM-DD>.md` or
    `%LOCALAPPDATA%\code-reviews\<project>-<YYYY-MM-DD>.md`).
  - **Never** write the review file inside the project workspace.

## 6. Hand Off

Point the user to the saved local artifact path and give a brief summary of the
High / Medium / Low counts and top takeaways without duplicating the full report.
