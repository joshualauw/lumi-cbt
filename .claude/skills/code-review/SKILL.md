---
name: code-review
description: Purely technical code review grounded in GLOSSARY.md (features/domain) and ARCHITECTURE.md (stack, libraries, conventions). Accepts an optional feature parameter (e.g., "/code-review exposures") to scope the review. Produces a recommendations artifact covering refactoring, abstractions, library updates/alternatives, and alignment with official library documentation. Use when the user types /code-review or asks for a technical code review.
argument-hint: "[feature]"
---

# Code Review

Perform a **purely technical** review of the codebase (or a specific feature) and output a structured recommendations artifact. Do not critique product scope, UX copy, or domain decisions—focus strictly on code quality, architecture alignment, and idiomatic use of the stack.

## 1. Load Context & Determine Scope

1. **Read `./GLOSSARY.md`** to understand the project's features, terminology, and boundaries.
2. **Read `./ARCHITECTURE.md`** to understand the tech stack, libraries, folder/layering rules, storage, testing rules, and any configured **MCP / Agent Tools**.
3. **Read the dependency manifest and lockfile** (e.g., `pubspec.yaml` / `pubspec.lock`, `package.json`, `pyproject.toml`) to record the **exact installed versions** of key libraries.
4. **Resolve scope**:
   - **Feature parameter provided** (e.g., `/code-review exposures` via `$ARGUMENTS`): match the argument against `GLOSSARY.md` Features (or a clear subsystem such as `db`, `theme`, `shared`). Focus the review on that slice: its feature folder, related DAOs/tables in `db/`, `shared/` helpers it uses, routes, and tests. If the argument is ambiguous, ask before proceeding.
   - **No parameter provided**: review the codebase systematically across app shell, `db/`, `shared/`, `theme/`, and features.

## 2. Check Official Docs (Tiered Lookup)

When evaluating library usage, version-specific features, or potential library replacements, follow this tiered rule:

1. **Use `ARCHITECTURE.md` `Docs` first**: Check the capability's `Docs` field under `## Capabilities` in `ARCHITECTURE.md`:
   - If an **MCP / Agent Tool** is named (e.g., `flutter_mcp`), call it directly.
   - If a **URL** is listed, fetch/read that link directly instead of searching from scratch.
2. **Fallback to manual browsing**: If `Docs` is empty/`TBD`, the link is stale, or the MCP is unavailable/broken, fall back to web search / browsing (`WebSearch` / `WebFetch`).
3. **Flag stale/broken `Docs`**: If manual browsing reveals a `Docs` entry in `ARCHITECTURE.md` is stale or broken, note the updated URL/tool in the review artifact so `ARCHITECTURE.md` can be updated via `/architect`.
4. **Verify, never guess**: Confirm every library feature, deprecation, or convention against the actual installed version (and latest stable version when recommending an upgrade).

## 3. Technical Review Lenses

Review the scoped code through four lenses:

1. **Abstraction & Refactoring**
   - Duplicated logic across widgets, screens, logic helpers, or DAOs that should be extracted.
   - Overly long functions/widgets, deep nesting, leaky abstractions, or dead/unused code.
2. **Library & Doc Alignment**
   - Custom helpers or manual boilerplate that duplicate features already built into the **installed version** of a library (e.g., *"Library X 3.1 provides `Y` natively instead of manual `Z`"*).
   - Forced or unidiomatic patterns where the framework or library offers a cleaner first-class convention.
3. **Better / Leaner Libraries**
   - Opportunities to adopt a well-supported library (or upgrade an existing one) to cut boilerplate, improve consistency, or reduce bug surface—respecting `ARCHITECTURE.md` constraints (e.g., offline-only, low-config, minimal dependencies).
4. **Architecture & Convention Drift**
   - Violations of `ARCHITECTURE.md` rules (e.g., queries outside `db/`, loose files at feature top level, `legacy/` code mixed into active files, hard-coded theme values, test rule violations).

## 4. Output: Recommendations Artifact

- **Read-only**: Do not edit project source files during `/code-review` unless the user asks to apply recommendations afterward.
- **Write a recommendations artifact** (e.g., a standalone markdown report file in a non-source/scratch location or a user-specified path, without modifying tracked source files), following `assets/code-review.template.md`.
- Organize the artifact with:
  - **Scope & Stack Snapshot**: Reviewed area, relevant library versions, and doc lookup method used (MCP/Agent Tool vs. browsing).
  - **Recommendations** (grouped by category or priority `High` / `Medium` / `Low`). Each item must include:
    - **Location**: file path(s) with line numbers and symbol names.
    - **Current Pattern**: what the code does today (verified by reading the file).
    - **Recommendation**: concrete refactoring, abstraction, library feature, or replacement.
    - **Why / Impact**: boilerplate/code reduction, consistency, maintainability, or alignment with official docs (cite version/doc).
- In your reply, point to the artifact and highlight only the top 2–3 highest-impact findings.
