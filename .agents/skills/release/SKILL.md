---
name: release
description: Prepare and build a Lumi release on dev (version bump in pubspec.yaml, verification, and release APK build), then hand off the git commit, merge, and push commands while respecting AGENTS.md git gates. Use when the user asks to release, cut a build, or bump the app version.
---

# Release

Verify and build the signed release `.apk` on `dev` with the bumped version, then hand off the git commands so `dev` is never committed before checks and the build pass.

## Steps

1. **Pre-flight check**
   - Confirm the current branch is `dev` and the working tree is clean (`git branch --show-current`, `git status --short`). If uncommitted changes exist, stop and ask how to handle them first.
   - Check what is being released (`git log main..dev --oneline`) and read the current `version:` in `pubspec.yaml` (format `MAJOR.MINOR.PATCH+BUILD`).

2. **Propose version bump**
   - Suggest the next semantic version and incremented `+BUILD` number based on `git log main..dev --oneline` (e.g. `MINOR` bump for new features, `PATCH` bump for fixes), or use the version the user already specified.
   - Wait for the user to confirm the target version before editing `pubspec.yaml`.

3. **Update `pubspec.yaml` (uncommitted)**
   - Update `version:` in `pubspec.yaml` to the confirmed version. Do not commit yet.

4. **Verify**
   - Run `flutter analyze` and `flutter test` on `dev`. If anything fails, stop and report (noting `pubspec.yaml` has the uncommitted version bump).

5. **Build release APK**
   - Run `flutter build apk --release` on `dev`. If it fails, stop and report.

6. **Hand off git commands**
   - Report the output path (`build/app/outputs/flutter-apk/app-release.apk`) and remind the user to sideload it.
   - Do not commit, merge, or push (`AGENTS.md`). Give the user the four commands to finish the release:
     1. Commit the version bump on `dev`:
        `git commit -m "build: bump version to <version>" pubspec.yaml`
     2. Merge `dev` into `main` locally (and return to `dev`):
        `git checkout main`, `git merge dev`, `git checkout dev`
     3. Push both branches:
        `git push origin dev main`
     4. Create the GitHub Release and attach the APK (using `v<MAJOR.MINOR.PATCH>`):
        `gh release create v<MAJOR.MINOR.PATCH> build/app/outputs/flutter-apk/app-release.apk#lumi-v<MAJOR.MINOR.PATCH>.apk --target main --title "v<MAJOR.MINOR.PATCH>" --generate-notes`
