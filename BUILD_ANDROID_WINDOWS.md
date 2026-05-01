# Build SwiftFetch on Windows

This project is a personal Android fork based on Gopeed.

## Current machine status

Detected on this PC:
- Android SDK exists at `D:\Python\musicplayer\android-sdk`
- `sdkmanager.bat` exists at `D:\Python\musicplayer\android-sdk\cmdline-tools\latest\bin\sdkmanager.bat`

Missing from `PATH` at the time this file was created:
- `go`
- `flutter`
- `java`
- `gradle`

## Required tools

- Go `1.25+`
- Flutter `3.38+`
- JDK `17`
- Android SDK

## Recommended environment variables

```powershell
$env:ANDROID_SDK_ROOT = 'D:\Python\musicplayer\android-sdk'
$env:ANDROID_HOME = $env:ANDROID_SDK_ROOT
```

If you want them persisted, set them in the Windows user environment settings.

## First-time mobile binding setup

Run from the project root:

```powershell
go install golang.org/x/mobile/cmd/gomobile@latest
go get golang.org/x/mobile/bind
gomobile init
```

## Build steps

From the project root:

```powershell
gomobile bind -tags nosqlite -ldflags="-w -s -checklinkname=0" -o ui/flutter/android/app/libs/libgopeed.aar -target=android -androidapi 21 -javapkg="com.gopeed" github.com/GopeedLab/gopeed/bind/mobile
```

Then build the Flutter APK:

```powershell
Set-Location ui/flutter
flutter pub get
flutter build apk
```

## Helper script

Use the included helper script from the project root:

```powershell
powershell -ExecutionPolicy Bypass -File .\build_android.ps1
```

The script:
- reuses the detected Android SDK path by default
- validates required tools
- generates `libgopeed.aar`
- runs `flutter pub get`
- builds the APK
