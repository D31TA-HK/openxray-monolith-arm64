# OpenXRay Monolith ARM64

Unofficial development notes and build tooling for an experimental Android ARM64/Vulkan engine compatibility project. Not affiliated with GSC Game World, OpenXRay, or the authors of Anomaly/GAMMA.

**This initial repository does not contain the hybrid engine.** It contains documentation and a build helper for an external checkout. The baseline instructions below build upstream OpenXRay Android, not our Anomaly/GAMMA-compatible build. The hybrid changes must be reviewed and released separately before the latter can be reproduced from this repository alone.

## Requirements

- Windows with PowerShell and Git for the documented build path.
- An ARM64 Android device with Vulkan. API 26 is the upstream minimum, not a guarantee of compatibility. Our experimental hybrid was tested on a Poco X8 Pro.
- For gameplay, a separately obtained game/mod installation that you are allowed to use. This repository does not provide game files, mod packs, or APKs.

## Build the upstream control

From a parent directory where you want the checkout, run:

```powershell
git clone https://github.com/rolipayr15/OpenXray16-Android-Port.git
git -C OpenXray16-Android-Port checkout --detach f5d6b2b215e44dcbfa9d17fbb73e87fbd1828925
git -C OpenXray16-Android-Port submodule update --init --recursive
```

From **this documentation repository**, run the helper with the path to the checkout. Read the Android SDK terms before using the explicit acceptance switch.

```powershell
.\Build-Android.ps1 -EngineRoot ..\OpenXray16-Android-Port -Bootstrap -AcceptSdkLicenses
```

The upstream toolchain uses JDK 17, SDK 36, NDK 29.0.14206865 and CMake 4.1.2. The APK normally lands in `android/app/build/outputs/apk/debug/app-debug.apk` under the external checkout. See the [upstream Android build guide](https://github.com/rolipayr15/OpenXray16-Android-Port/blob/f5d6b2b215e44dcbfa9d17fbb73e87fbd1828925/android/README.md) for toolchain details and supported games.

## Run locally

1. Back up your game saves. Use a test device/profile if you already have another app with package ID `org.openxray.android`: don't uninstall it just to work around a signature mismatch.
2. Install your locally built APK and launch it.
3. Copy a supported, legally obtained installation to storage accessible to the phone. Select the installation root in Android's folder picker. For the upstream control, start with Shadow of Chernobyl rather than assuming Anomaly/GAMMA support.
4. Start the engine. For a startup error, collect `adb logcat -s OpenXRay` and redact personal paths before sharing it.

## Hybrid compatibility work

The local development build experiments with Monolith compatibility for Anomaly 1.5.3/GAMMA, an Android touch launcher, and Vulkan performance fixes. It remains alpha: not every map or save is verified, fatal errors remain, and 60 FPS in ordinary gameplay has not been reached. The Monolith checkout used for reference was [`1ff278a7e`](https://github.com/themrdemonized/xray-monolith/tree/1ff278a7e097b58554fd01335a0cfd336c342029). It is not a second checkout to compile alongside the baseline.

## Scope and attribution

This repository doesn't vendor GSC engine code or game assets, third-party mod files, signing keys, or device data. Upstream code and external assets retain their own licenses. See [OpenXRay Android licensing](https://github.com/rolipayr15/OpenXray16-Android-Port/blob/f5d6b2b215e44dcbfa9d17fbb73e87fbd1828925/License.txt), [Monolith licensing](https://github.com/themrdemonized/xray-monolith/blob/1ff278a7e097b58554fd01335a0cfd336c342029/License.txt), and the applicable [GSC EULA](https://www.gsc-game.com/eula/) and [fan-content guidelines](https://www.gsc-game.com/guidelines/).
