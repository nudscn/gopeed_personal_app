param(
    [string]$AndroidSdkRoot = "D:\Python\musicplayer\android-sdk",
    [string]$ProjectRoot = "D:\Python\gopeed_personal_app",
    [string]$GoRoot = "C:\Program Files\Go",
    [string]$FlutterRoot = "C:\tools\flutter",
    [string]$JavaHome = "C:\Program Files\Microsoft\jdk-17.0.18.8-hotspot"
)

$ErrorActionPreference = "Stop"

function Add-PathEntry {
    param([string]$PathEntry)
    if ([string]::IsNullOrWhiteSpace($PathEntry)) {
        return
    }
    if (-not (Test-Path -LiteralPath $PathEntry)) {
        return
    }
    $currentPath = $env:PATH -split ';'
    if ($currentPath -notcontains $PathEntry) {
        $env:PATH = "$PathEntry;$env:PATH"
    }
}

function Require-Command {
    param([string]$Name)
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if (-not $cmd) {
        throw "Required command not found in PATH: $Name"
    }
    return $cmd
}

function Write-Step {
    param([string]$Message)
    Write-Host ""
    Write-Host "==> $Message" -ForegroundColor Cyan
}

if (-not (Test-Path -LiteralPath $ProjectRoot)) {
    throw "Project root not found: $ProjectRoot"
}

if (-not (Test-Path -LiteralPath $AndroidSdkRoot)) {
    throw "Android SDK root not found: $AndroidSdkRoot"
}

$env:JAVA_HOME = $JavaHome
$env:ANDROID_SDK_ROOT = $AndroidSdkRoot
$env:ANDROID_HOME = $AndroidSdkRoot
$env:CGO_ENABLED = "1"

$ndkRoot = Join-Path $AndroidSdkRoot "ndk"
if (Test-Path -LiteralPath $ndkRoot) {
    $ndkDir = Get-ChildItem -LiteralPath $ndkRoot -Directory |
        Sort-Object Name -Descending |
        Select-Object -First 1
    if ($ndkDir) {
        $env:ANDROID_NDK_HOME = $ndkDir.FullName
        $env:ANDROID_NDK_ROOT = $ndkDir.FullName
    }
}

Add-PathEntry (Join-Path $JavaHome "bin")
Add-PathEntry (Join-Path $GoRoot "bin")
Add-PathEntry (Join-Path $FlutterRoot "bin")
Add-PathEntry (Join-Path $AndroidSdkRoot "platform-tools")
Add-PathEntry (Join-Path $env:USERPROFILE "go\bin")

$go = Require-Command "go"
$flutter = Require-Command "flutter"
$null = Require-Command "java"
$gomobile = Get-Command "gomobile" -ErrorAction SilentlyContinue

if (-not $gomobile) {
    throw "Required command not found in PATH: gomobile. Run 'go install golang.org/x/mobile/cmd/gomobile@latest' first."
}

Write-Step "Using Android SDK at $AndroidSdkRoot"
Write-Host "go      : $($go.Source)"
Write-Host "flutter : $($flutter.Source)"
Write-Host "gomobile: $($gomobile.Source)"
if ($env:ANDROID_NDK_HOME) {
    Write-Host "ndk     : $env:ANDROID_NDK_HOME"
}

Write-Step "Generating Android mobile binding"
Set-Location $ProjectRoot
& gomobile bind -tags nosqlite -ldflags="-w -s -checklinkname=0" -o ui/flutter/android/app/libs/libgopeed.aar -target=android -androidapi 21 -javapkg="com.gopeed" github.com/GopeedLab/gopeed/bind/mobile

Write-Step "Fetching Flutter dependencies"
Set-Location (Join-Path $ProjectRoot "ui/flutter")
& flutter pub get

Write-Step "Building APK"
& flutter build apk

Write-Step "Done"
