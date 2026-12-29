# AGENTS.md — PulseTap

Project instructions for AI coding agents working in **PulseTap** (`online.prinako.pulsetap.app`).

## Overview

PulseTap is an Android-only gesture automation app combining:
- **Flutter UI & persistence** (`lib/`): Material 3 dark-slate UI, SQLite (`pulsetap.db`), `SharedPreferences`, `en-US` & `pt-BR` localization.
- **Native Android automation engine** (`android/app/src/main/kotlin/online/prinako/pulsetap/app/`): `PulseTapAccessibilityService`, `GestureRunner` (`dispatchGesture` via Kotlin coroutines), and `OverlayController` (`WindowManager` floating bar & draggable markers).

## Non-Negotiable Rules

1. **Never work on `main`:** Do not make edits, commits, or direct pushes on the `main` branch. Always create a dedicated feature/fix/chore branch (e.g., `feat/...`, `fix/...`, `chore/...`), commit there, push the branch, and open a Pull Request into `main`.
2. **Always use FVM** (`fvm flutter ...`, `fvm dart ...`). The SDK is pinned in `.fvmrc`.
3. **Use JDK 17 for Android Gradle builds** if the host default JDK is newer:
   ```bash
   JAVA_HOME=/usr/lib/jvm/java-17-openjdk fvm flutter build apk --debug
   ```
4. **Keep `en-US` and `pt-BR` in sync:** Every user-facing string belongs in `lib/l10n/app_strings.dart` (`AppStrings.enUs` and `AppStrings.ptBr`) and is read via `AppStringsScope.of(context)`. Android service strings live in `android/app/src/main/res/values/strings.xml` and `values-pt-rBR/strings.xml`.
5. **Keep Dart & Kotlin schemas in lockstep:** Changes to `ClickScript`, `ClickStep`, or `StopCondition` in `lib/models/click_script.dart` must match `android/app/src/main/kotlin/online/prinako/pulsetap/app/models/NativeScriptModels.kt` and platform channels `online.prinako.pulsetap.app/control` / `online.prinako.pulsetap.app/events`.
6. **Preserve overlay touch pass-through:** Target markers in `OverlayController.kt` must enable `FLAG_NOT_TOUCHABLE` while `GestureRunner` is running and clear it when paused/stopped.
7. **Keep widget tests isolated:** Use `InMemoryScriptRepository` and a fake `PulseTapBridge` in `test/` instead of touching native SQLite or live platform channels.

## Workspace Skills

Load the relevant skill before making changes in these areas:
- [flutter-fvm-workflow](.agents/skills/flutter-fvm-workflow/SKILL.md) — Flutter/Dart UI, localization, FVM commands, and test patterns.
- [flutter-android-platform-bridge](.agents/skills/flutter-android-platform-bridge/SKILL.md) — Platform channels, JSON schema updates, `GestureRunner`, and `OverlayController`.

## Verification Commands

Run these before completing a change:

```bash
fvm flutter analyze
fvm flutter test
JAVA_HOME=/usr/lib/jvm/java-17-openjdk fvm flutter build apk --debug
```
