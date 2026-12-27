[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$EngineRoot,
    [switch]$Bootstrap,
    [switch]$AcceptSdkLicenses
)

$ErrorActionPreference = 'Stop'
if ($Bootstrap -and -not $AcceptSdkLicenses) {
    throw 'SDK bootstrap requires explicit -AcceptSdkLicenses after reviewing the Android SDK terms.'
}
if ($AcceptSdkLicenses -and -not $Bootstrap) {
    throw '-AcceptSdkLicenses is only used together with -Bootstrap.'
}

$root = (Resolve-Path -LiteralPath $EngineRoot).Path
$android = Join-Path $root 'android'
$wrapper = Join-Path $android 'gradlew.bat'
if (-not (Test-Path -LiteralPath $wrapper -PathType Leaf)) {
    throw 'EngineRoot must point to a separate OpenXRay Android checkout.'
}
$oldSdk = $env:ANDROID_SDK_ROOT
$oldJava = $env:JAVA_HOME
Push-Location -LiteralPath $root
try {
    if ($Bootstrap) {
        $bootstrapScript = Join-Path $root 'misc/android/bootstrap-sdk.ps1'
        if (-not (Test-Path -LiteralPath $bootstrapScript -PathType Leaf)) {
            throw 'Bootstrap script not found in the selected engine checkout.'
        }
        & $bootstrapScript -AcceptLicenses
        if (-not $?) { throw 'Android SDK bootstrap failed.' }
    }
    $toolchains = Join-Path (Split-Path -Parent $root) '.toolchains'
    if (-not $env:ANDROID_SDK_ROOT) {
        $sdk = Join-Path $toolchains 'android-sdk'
        if (-not (Test-Path -LiteralPath $sdk -PathType Container)) {
            throw 'Set ANDROID_SDK_ROOT to a compatible SDK or run with -Bootstrap.'
        }
        $env:ANDROID_SDK_ROOT = $sdk
    }
    & $wrapper -p $android assembleDebug
    if ($LASTEXITCODE -ne 0) { throw "Gradle failed with exit code $LASTEXITCODE." }
    $apk = Join-Path $android 'app/build/outputs/apk/debug/app-debug.apk'
    if (-not (Test-Path -LiteralPath $apk -PathType Leaf)) {
        throw 'Gradle succeeded but the expected debug APK was not found.'
    }
    Write-Output $apk
} finally {
    $env:ANDROID_SDK_ROOT = $oldSdk
    $env:JAVA_HOME = $oldJava
    Pop-Location
}
