\
# BlockLauncher — launchable Android build route

## Why this build kit uses Amethyst

The earlier BlockLauncher Kotlin prototype had a UI and partial download helpers, but it did not contain an Android JVM, graphics translation, LWJGL integration, native libraries, or a real Minecraft process launcher. It therefore could not launch the Java game.

The most reliable way to produce a genuinely launch-capable Android build without reimplementing those difficult systems is to build on **Amethyst-Android**, an existing Android Java Edition launcher based on PojavLauncher. Its upstream project documents support for Minecraft Java versions, Forge and Fabric, mobile JREs, OpenGL, OpenAL, touch/input controls, and a Gradle build task.

This kit clones that upstream project, changes the visible app label to `BlockLauncher`, and builds its debug APK. It does not copy proprietary Minecraft game files into the APK.

Upstream:
- Repository: https://github.com/AngelAuraMC/Amethyst-Android
- Build branch: `v3_openjdk`
- License: GNU LGPL v3 (see upstream repository for full license and notices)
- Build task: `:app_pojavlauncher:assembleDebug`

## Requirements

- A computer with internet access
- Git with submodule support
- JDK configured in `JAVA_HOME`
- Android SDK and the Android NDK versions expected by the upstream project
- Python 3 (used only to change the app label)
- Enough disk space for the source tree, native dependencies and Android build outputs

Do not put the checkout in a path containing spaces; upstream documents an `ndk-build` path issue.

## Windows

Open PowerShell in this folder and run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\build-blocklauncher.ps1
```

## Linux / macOS

```bash
chmod +x build-blocklauncher.sh
./build-blocklauncher.sh
```

The scripts clone the upstream repository into `BlockLauncher-runtime`, initialize submodules, change the app label, run the upstream Gradle task, then copy the APK to:

`output/BlockLauncher-debug.apk`

## What the result is

The APK is the Amethyst Android launcher runtime with the displayed app name changed to BlockLauncher. It is intended to provide the actual Android Java runtime/game launching capability that the original prototype lacked. First-run setup, account sign-in, game download and device compatibility still need to be tested on your phone/tablet. Performance and compatibility depend on device CPU/GPU, Android version, Minecraft version, and mod set.

## Important limitations

- This build kit does not independently implement a new Microsoft/Xbox authentication stack. It relies on the upstream launcher's account flow. Test that flow and ownership verification before relying on it.
- The APK is a debug build, not a Play Store-ready signed release.
- It has not been compiled or tested in this environment. The build script runs the actual upstream Gradle build on your computer.
- The prior Kotlin prototype is not merged into the runtime. It remains a separate scaffold and should not be represented as the backend for this APK.
- Do not redistribute Minecraft JARs/assets. The player must use a legitimate Minecraft Java account and obtain game files through the launcher.
- If you distribute a modified Amethyst build, comply with LGPLv3, preserve required notices, and provide corresponding source/changes as required by that license. Review all upstream third-party licenses before redistribution.

## Branding note

Only the app label is changed automatically. The package ID, internal strings, icons, and upstream credits remain unchanged. This avoids breaking upstream Android components or third-party integrations through broad search-and-replace.
