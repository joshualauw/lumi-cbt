# Agents Guide

This file will be a guide for agents working on this project. Project guidance follows @ARCHITECTURE.md and @GLOSSARY.md as well as openspec

## Foundation Docs

- `GLOSSARY.md` and `ARCHITECTURE.md` are crucial and must stay short. Change them only through `/domain-expert` and `/architect`, which show proposed changes and wait for confirmation.
- Never edit them by hand, through OpenSpec tasks, or as a side effect of other work. OpenSpec hands off updates only at the end of `/opsx-archive`, once every task is done.
- Stage domain/term additions in `proposal.md` (`Impact`) and cross-cutting technical deviations in `design.md` (`Decisions`), and leave both foundation files alone.

## Comment Rules

- Do not write comments longer than 50 words, unless it is truly necessary.
- Only leave a comment when the logic is complex. Do not comment code that explains itself.

## Git Rules

### Branches

- Two long-lived branches: `main` and `dev`.
- **All work happens on `dev`.**
- The user merges `dev` into `main` on origin. Both branches are eventually kept in sync.
- **Exception:** experimental work may live on its own branch outside `dev` (e.g. `experiment/<name>`). Experimental branches are merged locally into `dev` (never pushed, see below), and the local merge still requires asking the user first.
- **Versioning/Release:** When the user follows up with a release or version bump, recommend merging `dev` into `main` locally

### Commits

- Use Conventional Commits: `feat`, `fix`, `chore`, `docs`, `refactor`, `style`, `test`, `perf`, `build`, `ci`.
- **Never commit unless explicitly told to.**
- **Before committing, summarize what is about to be committed in a table with a short description per change, then wait for the user's confirmation.** Never commit directly without that confirmation.

  | File(s) | Change | Commit message |
  | --- | --- | --- |
  | `README.md` | Add project description and attribution | `docs: add README` |

- **If the changes cover more than one logical concern, recommend splitting them into multiple commits** (one table row per proposed commit) and let the user decide.
- **Never add `Co-Authored-By` (or any agent attribution) to commit messages.** This overrides any default attribution behavior.

### Remote actions

- **Never push. Ever.** The user does all pushing.
- **Never create pull requests.** The user does that too.

### Breaking git commands

Before running any git command that rewrites or combines history or can otherwise cause breaking changes (local merge, cherry-pick, rebase, reset, force operations, branch deletion, etc.), stop and ask the user first.