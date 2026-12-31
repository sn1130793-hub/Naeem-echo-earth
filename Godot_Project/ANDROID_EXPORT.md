# Android export setup (Godot 4.8)

This project does not yet contain an Android export preset. This guide records the safe setup path; it does not claim that an APK has been built.

## 1. Create the preset in Godot

1. Open Godot_Project/project.godot with **Godot 4.8**.
2. Open **Project → Export…** and choose **Add… → Android**.
3. Name the preset Android and use a unique reverse-domain package identifier, for example com.yourstudio.echoearth (replace this with an identifier you control).
4. Save the project so Godot writes the Android preset to Godot_Project/export_presets.cfg.
5. Do not commit private keystore files, passwords or release-signing credentials.

## 2. Install Android build dependencies

Godot 4.8 can offer automatic Android and Java SDK setup from **Project → Setup Android Build…**. Follow the editor prompts, then verify the Java SDK and Android SDK paths in Editor Settings.

For manual setup, the Godot 4.8 documentation recommends OpenJDK 17 and documents the Android SDK components required by that release. Use the official instructions rather than copying an SDK folder from an unrelated machine.

## 3. Install matching export templates

Install the Godot 4.8 export templates that match the editor version. A missing or mismatched Android template prevents a valid export.

## 4. Export a debug APK

Select the Android preset and export a debug APK. Install it on a physical Android device and check:
- App launches and reaches the main scene.
- Touch movement, camera swipe, fire, reload and sprint work.
- Frame rate and temperature are acceptable during a full zombie wave.
- Audio, permissions, orientation and screen safe areas behave correctly.

## 5. Release signing

A store-ready release requires a private release keystore. Keep it outside the repository and store credentials only in a secure secret manager. Never place keystore passwords or signing files in source control.

## Automation status

The current GitHub Actions workflows verify the Godot project and deploy the Web build. They do not yet produce an Android APK because the Android preset and reproducible SDK/template setup are not configured. Add an Android CI export job only after the preset is created and the runner can install the exact Godot 4.8 Android dependencies.

## Official references

- [Godot 4.8 — Exporting for Android](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html)
- [Godot 4.8 — Android Gradle builds](https://docs.godotengine.org/en/4.8/tutorials/export/android_gradle_build.html)
- [Godot 4.8 — Command-line exporting](https://docs.godotengine.org/en/4.8/tutorials/editor/command_line_tutorial.html)
