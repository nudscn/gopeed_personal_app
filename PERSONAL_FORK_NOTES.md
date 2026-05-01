# SwiftFetch Personal Fork

This workspace contains a personal-use Android fork of Gopeed.

Why this project was chosen:
- It already supports `HTTP`, `BitTorrent`, `Magnet`, and `ED2K`.
- It has an Android build target in the main repository.
- Upstream is active, so future merges are realistic.

What was customized:
- Android app/package branding changed from `Gopeed` to `SwiftFetch`.
- Default system download folder name changed to `Downloads/SwiftFetch`.
- In-app update checks disabled for the personal fork to avoid pointing users to upstream releases.
- Remote release checks, analytics, extension store access, tracker subscription updates, and GitHub mirror probing were disabled for local-only use.
- Extension management was reduced to local installation and local configuration only.

Local-only behavior:
- The app should only connect to the download targets you add manually.
- The app should not proactively contact fixed upstream services such as `gopeed.com`, `api.github.com`, `raw.githubusercontent.com`, or `google-analytics.com`.
- BitTorrent and Magnet tasks still contact their own trackers and peers as part of normal downloading.
- If you manually configure webhook, proxy, or ED2K server settings, those endpoints can still be contacted by design.

Recommended next steps:
- Install Go, Flutter, JDK 17, and `gomobile`.
- Reuse the existing Android SDK at `D:\Python\musicplayer\android-sdk`.
- Follow [BUILD_ANDROID_WINDOWS.md](D:\Python\gopeed_personal_app\BUILD_ANDROID_WINDOWS.md).
- If you want your own release flow later, point the updater logic to your own GitHub repo.
