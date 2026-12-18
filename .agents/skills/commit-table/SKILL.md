---
name: commit-table
description: Summarize uncommitted changes in a commit table with Conventional Commit messages, recommend splitting by logical concern, and wait for explicit confirmation before committing. Use when the user types /commit-table, asks for a commit table, or asks to commit changes.
---

# Commit Table

Prepare a clear commit plan and get explicit confirmation on the exact table before running `git commit`.

## Steps

1. **Inspect working tree**
   - Run `git status --short` (and `git diff --stat` if helpful) to list all modified, added, and untracked files.
   - If the working tree is clean, tell the user and stop.

2. **Group by logical concern**
   - If changes span more than one logical concern, recommend splitting them into multiple commits (one table row per proposed commit).
   - Use Conventional Commits (`feat`, `fix`, `chore`, `docs`, `refactor`, `style`, `test`, `perf`, `build`, `ci`).

3. **Present the table and wait**
   - Show the proposed commits in this format:

     | File(s) | Change | Commit message |
     | --- | --- | --- |
     | `README.md` | Add project description and attribution | `docs: add README` |

   - **Wait for explicit confirmation** before staging or committing anything.
   - **If the user changes the grouping or message** (e.g., *"I prefer single commit"* or asking to merge/split rows), **present the updated commit table first and wait for confirmation again**—never commit directly on a re-grouping request without showing the updated table and message.

4. **Commit on confirmation**
   - Stage only the files for each confirmed row and commit with the confirmed message.
   - **Never add `Co-Authored-By`** (or any agent attribution) to commit messages.
