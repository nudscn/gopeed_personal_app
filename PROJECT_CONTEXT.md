# Project Context

This file preserves the working context for Codex after moving this project over from earlier VS Code-based work.

## Project

- Name: `gopeed_personal_app`
- Product name: `SwiftFetch`
- Purpose: personal-use Android BT/magnet downloader based on Gopeed
- Root: `D:\Python\gopeed_personal_app`
- Repo type: existing Git repository

## Current Goal

Maintain a personal Android downloader fork that stays usable on-device while minimizing unwanted fixed upstream network calls.

## Fork Direction

This project was chosen because upstream already supports:

- `HTTP`
- `BitTorrent`
- `Magnet`
- `ED2K`

## Personal Fork Decisions

- app branding changed from `Gopeed` to `SwiftFetch`
- Android package changed for the personal fork
- default download folder changed to `Downloads/SwiftFetch`
- update checks to upstream releases were disabled
- analytics, extension store access, tracker-subscription updates, and GitHub mirror probing were disabled for local-only use
- extension management was reduced to local install and local configuration

## Local-Only Intent

The app should not proactively contact fixed upstream services such as:

- `gopeed.com`
- `api.github.com`
- `raw.githubusercontent.com`
- `google-analytics.com`

Normal download-related network behavior still exists for:

- direct download targets you add
- BitTorrent trackers and peers
- any webhook/proxy/ED2K endpoints you manually configure

## Build Status

As of `2026-05-01`, this project has already reached:

- successful `libgopeed.aar` generation
- successful Android `release APK` build
- successful device install
- successful basic startup verification on Android

Known output path:

- [app-release.apk](D:\Python\gopeed_personal_app\ui\flutter\build\app\outputs\flutter-apk\app-release.apk)

## Key Docs

- personal fork summary: [PERSONAL_FORK_NOTES.md](D:\Python\gopeed_personal_app\PERSONAL_FORK_NOTES.md)
- Windows build steps: [BUILD_ANDROID_WINDOWS.md](D:\Python\gopeed_personal_app\BUILD_ANDROID_WINDOWS.md)
- helper build script: [build_android.ps1](D:\Python\gopeed_personal_app\build_android.ps1)

## What Prior Chat History Likely Contained

- why Gopeed was chosen as the base project
- how the fork was made more local-only
- how branding and package IDs were changed
- how the Windows build chain was repaired
- how the first APK and device verification were completed

This file is the durable replacement for relying on earlier chat memory alone.

## Next Recommended Work

1. Run real download smoke tests for HTTP and Magnet tasks.
2. Decide whether to keep the current package name and icon long term.
3. Clean deeper repo leftovers only after runtime behavior is stable.
4. If needed later, add your own release flow instead of upstream update logic.

## Codex Handoff Notes

- Open this folder directly as a Codex project.
- Read this file first, then `PERSONAL_FORK_NOTES.md`.
- Preserve the local-only fork direction unless you explicitly choose to re-enable remote features.
