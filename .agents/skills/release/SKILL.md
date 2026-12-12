---
name: release
description: Prepare and build a Lumi release from dev to main (version bump in pubspec.yaml, verification, local merge, and release APK build) while respecting AGENTS.md git gates. Use when the user asks to release, cut a build, or bump the app version.
---

# Release

Cut a local release from `dev` to `main` and build the signed release `.apk`, keeping every `AGENTS.md` confirmation gate intact.

## Steps

1. **Pre-flight check**
   - Confirm the current branch is `dev` and the working tree is clean (`git branch --show-current`, `git status --short`). If uncommitted changes exist, stop and ask how to handle them first.
   - Check what is being released (`git log main..dev --oneline`) and read the current `version:` in `pubspec.yaml` (format `MAJOR.MINOR.PATCH+BUILD`).

2. **Propose version bump**
   - Suggest the next semantic version and incremented `+BUILD` number based on `git log main..dev --oneline` (e.g. `MINOR` bump for new features, `PATCH` bump for fixes), or use the version the user already specified.
   - Wait for the user to confirm the target version before editing `pubspec.yaml`.

3. **Bump version and commit on `dev`**
   - Update `version:` in `pubspec.yaml`.
   - Show the `AGENTS.md` commit table (`pubspec.yaml` | `Bump version to <version>` | `build: bump version to <version>`) and wait for confirmation before committing on `dev` (no `Co-Authored-By`).

4. **Verify before merging**
   - Run `flutter analyze` and `flutter test` on `dev`. If anything fails, stop and report instead of merging or building.

5. **Merge `dev` into `main` locally**
   - Per `AGENTS.md`, ask explicit confirmation before running `git merge`.
   - After confirmation, run:
     - `git checkout main`
     - `git merge dev`
     - `git checkout dev`
   - Never push to any remote (`AGENTS.md`).

6. **Build release APK**
   - Run `flutter build apk --release` (from `main` or `dev`—after merge both point to the same commit; if building from `main`, switch back to `dev` afterward).
   - Report the output path (`build/app/outputs/flutter-apk/app-release.apk`) and remind the user to sideload and run `git push origin dev main` when ready.
