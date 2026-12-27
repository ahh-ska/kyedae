<img width="1917" height="1197" alt="image" src="https://github.com/user-attachments/assets/e983f7e6-88bc-4148-829a-ddcad84494ab" /><div align="center">

<img src="assets/icon/icon_without.png" alt="Kyedae logo" width="96" />

# Kyedae

### Spaced repetition vocabulary app

[![version](https://img.shields.io/github/v/release/ahh-ska/Kyedae?label=version&color=e05d44)](https://github.com/ahh-ska/Kyedae/releases)
[![license](https://img.shields.io/github/license/ahh-ska/Kyedae?color=4c1)](LICENSE)
[![stars](https://img.shields.io/github/stars/ahh-ska/Kyedae?color=grey)](https://github.com/ahh-ska/Kyedae/stargazers)
![language](https://img.shields.io/github/languages/top/ahh-ska/Kyedae?color=0175C2)
![platform](https://img.shields.io/badge/Android-7.0%2B-brightgreen)
![telemetry](https://img.shields.io/badge/telemetry-zero-blue)

**[Install](#install) · [What it does](#what-it-does) · [Privacy](#privacy) · [Build](#build-from-source) · [Report a bug](https://github.com/ahh-ska/Kyedae/issues)**

</div>

---

Kyedae is an offline Android vocabulary app built in Flutter around C. K. Ogden's 850 Basic English words across 10 languages. Everything stays on your device in a local SQLite database. There are no accounts, ads, analytics, crash reporters, or Google Play Services dependencies.

<p align="center">
  <img src="assets/screenshots/sc1.png" width="15%" alt="Language Packs" />
  <img src="assets/screenshots/sc2.png" width="15%" alt="SRS Quiz" />
  <img src="assets/screenshots/sc3.png" width="15%" alt="Learn with Flashcards" />
  <img src="assets/screenshots/sc4.png" width="15%" alt="Material 3 Themes" />
  <img src="assets/screenshots/sc5.png" width="15%" alt="850 Basic Words" />
  <img src="assets/screenshots/sc6.png" width="15%" alt="Progress" />
</p>

## Install

Requires Android 7.0 (API 24) or newer.

| Source | Status | How to get it |
| :--- | :--- | :--- |
| **GitHub Releases** | Available | Download the latest `Kyedae-v*.apk` from [Releases](https://github.com/ahh-ska/Kyedae/releases) |
| **Obtainium** | Available | Add `https://github.com/ahh-ska/Kyedae` as an app source |

GitHub Releases and Obtainium serve the same signed APK, so they update over each other cleanly. Each release includes a SHA-256 checksum.

After installing:
1. Open **Kyedae**.
2. Open **Language Packs** and download any language you want to study.
3. Packs are verified via SHA-256 and saved locally for offline use.

## What it does

### Learning & SRS
* Uses C. K. Ogden's 850 Basic English words grouped across five categories into 10-word lessons.
* Schedules reviews with a standalone SM-2 spaced-repetition engine written in Dart.
* Includes flashcards, quizzes, progress stats, and local streak tracking.
* Plays local `.opus` audio for every word.

### Language Packs
* Supports 10 languages: German (`de`), Dutch (`nl`), Spanish (`es`), Russian (`ru`), French (`fr`), Italian (`it`), Swedish (`sv`), Korean (`ko`), Chinese (`zh`), and Japanese (`ja`).
* Packs are hosted separately in [kyedaeapp/kyedae-packs](https://github.com/kyedaeapp/kyedae-packs) as SHA-256 verified zip archives.
* You can download only the languages you need, update them in place, or delete them to free up space.

### Customization & Backups
* Material Design 3 interface with customizable color themes.
* Manual per-language JSON backup export and import.

## Privacy

* No analytics, crash reporting SDKs, Firebase, or Google Play Services.
* All study data, settings, and downloaded packs stay inside the app's local storage.
* Network access is only used when you manually download or check for language pack updates from GitHub Releases.

Full privacy policy: [kyedaeapp.github.io/kyedae-packs](https://kyedaeapp.github.io/kyedae-packs/).

## Build from source

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install) and Android SDK (API 24+).

```bash
git clone https://github.com/ahh-ska/Kyedae.git
cd Kyedae
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter build apk --release
```

Release signing reads `android/key.properties` pointing to a keystore outside the repository. Neither file is tracked in Git.

## Packaging details

| Field | Value |
| :--- | :--- |
| **Application ID** | `io.github.ahhska.kyedae` |
| **Min / target SDK** | 24 (Android 7.0) / 36 |
| **License** | [GPLv3](LICENSE) |
| **Source tag** | Each release is tagged with its version name |
| **Language** | Dart (Flutter). Python is used only for offline pack generation. |

## Under the hood

| Layer | Choice |
| :--- | :--- |
| **UI** | Flutter with Material Design 3 |
| **Persistence** | Drift (SQLite) for progress and cards; local files for `.opus` audio |
| **SRS Engine** | Custom Dart SM-2 implementation |
| **Audio** | Local `.opus` playback |
| **Packs** | Remote `manifest.json` + SHA-256 verified `.zip` releases |

## License

See the [LICENSE](LICENSE) file for details.

<div align="center">
  <img src="assets/icon/icon_without.png" alt="Kyedae" width="40" /><br/>
  <sub>Kyedae</sub>
</div>
