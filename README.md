# Akariz Nihongo (akariz_nihongo_bridge)

Tri-language (Japanese • English • Myanmar) JLPT N5–N4 & JFT-Basic A1–A2 Self-Study Flutter App (all 104 chapters bundled offline, with on-demand remote listening audio/images).

Repo URL: https://github.com/LAM211/Akariz_Nihongo_bridge

## Build Android APK
- **GitHub Actions**: Upload all files to your repository and run Actions -> Build Flutter Android APK -> Download `app-release.apk`.
- **Local Flutter SDK**: Run `flutter pub get && flutter build apk --release` (build APK first, connect GitHub later anytime!).

## On-Demand Listening Media (Keeps APK Small)
Place MP3 and JPG files in `remote_content/listening_media/` (e.g., `lst_mnn_01_01.mp3`, `lst_mnn_01_01.jpg`). Users download and cache only the chapters they study.

## Remote Lesson & App Updates
1. Lesson content updates: Edit `remote_content/meta.json` and chapter JSON files.
2. App APK updates: Edit `remote_content/app_version.json` (`latest_build` + `apk_download_url`).
