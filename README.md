<div align="center">
  <img src="assets/icon/lumi_icon.png" alt="Lumi CBT icon" width="96" height="96" />
  <h1>Lumi CBT</h1>
  <p>A personal, offline Flutter app for capturing anxious thoughts and working through CBT exercises.</p>
</div>

---

## Why Lumi?

Lumi replaces paper CBT worksheets with a calm, distraction-free mobile app designed for everyday use.

- **100% offline & local:** All data is stored on-device in SQLite. No accounts, no backend, no analytics, and Android cloud auto-backup is disabled (`android:allowBackup="false"`).
- **Calm, non-childish UI:** Built with Material 3 around a matte-green palette (`#3F6148`) with System, Light, and Dark themes.
- **Full data ownership:** Export your entire database as a portable JSON backup, import a backup to restore, or wipe everything in one tap.

---

## Screenshots

| Diary | Thoughts | Thought detail | Supplements |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/diary.png" alt="Diary screen" width="200" /> | <img src="screenshots/thoughts.png" alt="Thoughts screen" width="200" /> | <img src="screenshots/thought_detail.png" alt="Thought detail screen" width="200" /> | <img src="screenshots/supplements.png" alt="Supplements screen" width="200" /> |

---

## Features

- **Diary:** Log one entry per day on a month calendar with a 0–5 emoji mood scale, optional journal notes, and optional Daily basics (sleep, movement, and eating).
- **Thoughts:** Capture situations, anxious thoughts, starting belief ratings (1–10), and priorities (`low`, `medium`, `high`). Search by wording and sort by priority, belief rating, or creation date.
- **Exercises:** Work any saved thought through four guided exercises—saveable at any stage with automatic doneness tracking (`m/n`) and separate view and edit modes:
  - *Control check* — separate what is in your control from what is not, and how to let go.
  - *Body feelings* — map where you feel a thought physically and how strongly.
  - *Detective* — gather clues for and against the thought, then write a realistic alternative.
  - *Brace yourself* — plan for facing the situation again (worst, best, and most likely outcomes).
- **Exposures & Rescoring:** Record exposures against a thought directly from the Diary (0–10 score + optional note) and rescore your belief rating over time with full rating history.
- **Supplements:** Keep standalone living records not tied to any thought:
  - *Coping kit*
  - *Things I like about me*
  - *People around me*
  - *Assertiveness regulator*
- **Settings:** Switch between System default, Light, and Dark themes; export/import JSON backups; delete all data; and view app version & attribution in About.

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.14.2`)
- Android SDK with NDK `30.0.16248370` (configured in `android/app/build.gradle.kts`)

### Run locally

```bash
git clone https://github.com/joshualauw/lumi-cbt.git
cd lumi-cbt
flutter pub get
flutter run
```

> **Note:** Debug builds use the `com.joshualauw.lumi_cbt.debug` application ID (`Lumi CBT Dev`), so you can run development builds side-by-side with a release install without overwriting your data.

### Run checks

```bash
flutter analyze
flutter test
```

---

## Building a Release APK (Android)

1. Generate a release keystore (keep it backed up somewhere safe outside the repository):

   ```bash
   keytool -genkeypair -v -keystore android/lumi-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias lumi
   ```

2. Copy [`android/key.properties.example`](android/key.properties.example) to `android/key.properties` and fill in your keystore password, key password, and alias (`android/key.properties` and `*.jks` are gitignored).
3. Build the signed APK:

   ```bash
   flutter build apk --release
   ```

   The output APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

---

## Attribution & Disclaimer

- Exercises and supplements are inspired by *CBT Toolbox for Children & Adolescents* (Phifer, Crowder, Elsenraat, Hull; PESI, 2017).
- Lumi CBT is a personal self-help and homework tool, not a medical device or a substitute for professional mental health care.
