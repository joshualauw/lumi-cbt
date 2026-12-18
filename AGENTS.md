# Agents Guide

This file will be a guide for agents working on this project.

## Foundation Docs

- `GLOSSARY.md` and `ARCHITECTURE.md` are crucial and must stay short. Change them only through `/domain-expert` and `/architect`, which show proposed changes and wait for confirmation.
- Never edit them by hand or as a side effect of other work.

## Workflow

This project uses OpenSpec (`openspec/`) as its primary implementation loop (`explore → propose → apply → archive`). Check the project skills for details on each workflow and helper command.

## Comment Rules

- Do not write comments longer than 50 words, unless it is truly necessary.
- Only leave a comment when the logic is complex. Do not comment code that explains itself.

## Git Rules

### Branches

- Two long-lived branches: `main` and `dev`.
- **All work happens on `dev`.**
- The user merges `dev` into `main` on origin. Both branches are eventually kept in sync.
- **Exception:** experimental work may live on its own branch outside `dev` (e.g. `experiment/<name>`). Experimental branches are merged locally into `dev` (never pushed, see below), and the local merge still requires asking the user first.

### Commits

**Never commit unless explicitly told to.** Let user use `/commit-table` instead to summarize changes in a table and wait for the user's confirmation.

### Remote actions

- **Never push. Ever.** The user does all pushing.
- **Never create pull requests.** The user does that too.
- **Always confirm with user** for everything involving remote actions.

### Breaking git commands

Before running any git command that rewrites or combines history or can otherwise cause breaking changes (local merge, cherry-pick, rebase, reset, force operations, branch deletion, etc.), stop and ask the user first.