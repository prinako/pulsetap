<p align="center">
  <img src="assets/images/app_icon.png" alt="PulseTap Logo" width="120" height="120" />
</p>

<h1 align="center">PulseTap</h1>

<p align="center">
  Modern Android auto-clicker and gesture automation utility built with <strong>Flutter (FVM)</strong> and a native <strong>Kotlin AccessibilityService</strong> engine.
</p>

<p align="center">
  <img alt="Platform" src="https://img.shields.io/badge/platform-Android%207.0%2B%20(API%2024--36)-34D399?style=flat-square" />
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-FVM%203.50.4-38BDF8?style=flat-square" />
  <img alt="Kotlin" src="https://img.shields.io/badge/Android-Kotlin%20Coroutines-A78BFA?style=flat-square" />
  <img alt="Languages" src="https://img.shields.io/badge/i18n-en--US%20%7C%20pt--BR-2563EB?style=flat-square" />
  <img alt="License" src="https://img.shields.io/badge/license-MIT-F59E0B?style=flat-square" />
</p>

---

## Features

- **Single-Target, Multi-Target & Pinch Gestures** — Rapid single-point tapping, multi-step tap & swipe sequences, and 2-finger pinch gestures.
- **Screen Vision (`MediaProjection` + C++17 JNI)** — Self-contained `libpulsetap_vision.so` (~7 KB per ABI via NDK/CMake) providing fast RGBA color matching and coarse-to-fine NCC image template matching, with conditional step branching (`onMatch` / `onMiss` jump, retry, skip, or stop).
- **Notification Triggers & Scheduled Runs** — `NotificationListenerService` rules (app package, title/body filters, cooldown) and `AlarmManager` + `BOOT_COMPLETED` scheduled runs that survive reboots.
- **Home-Screen Shortcuts** — Pin any script directly to the Android home screen via `ShortcutManagerCompat`.
- **Pro Floating Control Bar** — Native `WindowManager` (`TYPE_ACCESSIBILITY_OVERLAY`) capsule with collapsible mini-pill mode, per-script position memory, active-step emerald highlight ring, `FLAG_NOT_TOUCHABLE` touch pass-through while running, and **Volume-Down emergency stop**.
- **Folders, JSON Import/Export & Execution Logs** — SQLite v3 (`pulsetap.db`) storage with folder filtering, validated JSON clipboard export/import, live marker preview, and level-filtered run logs.
- **Bilingual UI (`en-US` & `pt-BR`)** — Instant in-app language switcher (`System`, `English (US)`, `Português (BR)`) plus localized Android service labels.
- **CI/CD & Release Builds** — GitHub Actions CI (`analyze`, `test`, `build apk`) + tag-triggered release workflow and R8/ProGuard rules.

---

## Architecture

PulseTap separates the UI/storage layer (Dart/Flutter) from Android's privileged gesture and overlay APIs (Kotlin), connected via typed platform channels:

```mermaid
flowchart LR
    subgraph Flutter["Flutter UI (Dart / FVM)"]
        UI["Home • Script Editor • Permissions • Settings • Logs"]
        DB["SQLite (pulsetap.db) + SharedPreferences"]
        Bridge["PulseTapBridge (MethodChannel + EventChannel)"]
        UI --> DB
        UI --> Bridge
    end

    subgraph Android["Android Native (Kotlin)"]
        Main["MainActivity (online.prinako.pulsetap.app)"]
        Svc["PulseTapAccessibilityService"]
        Runner["GestureRunner (Coroutines + dispatchGesture)"]
        Overlay["OverlayController (Floating Bar + Markers)"]
        Main <--> Svc
        Svc --> Runner
        Svc --> Overlay
        Overlay <--> Runner
    end

    Bridge <-->|"online.prinako.pulsetap.app/control\nonline.prinako.pulsetap.app/events"| Main
```

---

## Project Structure

```text
pulsetap/
├── .fvmrc                                # Pinned Flutter version (FVM)
├── .agents/skills/                       # Workspace agent skills for Flutter & Android bridge
│   ├── flutter-fvm-workflow/SKILL.md
│   └── flutter-android-platform-bridge/SKILL.md
├── assets/images/app_icon.png            # PulseTap icon asset
├── lib/
│   ├── main.dart                         # PulseTapApp & AppShell (bottom navigation)
│   ├── theme/app_theme.dart              # Dark-slate Material 3 design system
│   ├── l10n/app_strings.dart             # en-US & pt-BR localization
│   ├── models/click_script.dart          # Script, step, stop-condition, settings & state models
│   ├── data/script_repository.dart       # SQLite + SharedPreferences persistence
│   ├── services/pulsetap_bridge.dart     # MethodChannel & EventChannel client
│   └── screens/                          # Home, Script Editor, Permissions, Settings, Logs
├── android/app/src/main/
│   ├── AndroidManifest.xml
│   ├── res/                              # Adaptive icons, Accessibility config, en/pt-BR strings
│   └── kotlin/online/prinako/pulsetap/app/
│       ├── MainActivity.kt               # Channel handler & Android settings intents
│       ├── models/NativeScriptModels.kt  # JSON schema matching Dart models
│       ├── overlay/OverlayController.kt  # Floating bar, draggable markers & swipe lines
│       └── service/                      # PulseTapAccessibilityService, GestureRunner, EventBus
└── test/                                 # Unit, bridge & widget tests
```

---

## Getting Started

### Prerequisites

- [FVM (Flutter Version Management)](https://fvm.app/)
- Android SDK (API 24–36) and `adb`
- **JDK 17** for Android Gradle builds

### Setup & Run

```bash
# 1. Install and activate the pinned Flutter SDK via FVM
fvm install
fvm use

# 2. Fetch Dart/Flutter dependencies
fvm flutter pub get

# 3. Run static analysis and tests
fvm flutter analyze
fvm flutter test

# 4. Build the Android debug APK (set JAVA_HOME to JDK 17 if your default JDK is newer)
JAVA_HOME=/usr/lib/jvm/java-17-openjdk fvm flutter build apk --debug

# 5. Install on a connected Android device or emulator
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

### Android 13+ Sideloading Note

When installing via `adb` or a sideloaded APK on Android 13+, Android restricts Accessibility toggles by default:

1. Open **Settings → Apps → PulseTap** (App Info).
2. Tap the top-right menu (`⋮`) → **Allow restricted settings**.
3. Return to **PulseTap → Access** and enable **PulseTap Service** in Accessibility Settings.

---

## Agent Skills

This repository includes workspace skills under `.agents/skills/` for AI coding agents:

- **`flutter-fvm-workflow`** — FVM command conventions, JDK 17 Gradle builds, `en-US`/`pt-BR` localization rules, and widget/unit testing patterns.
- **`flutter-android-platform-bridge`** — Maintaining the Dart ↔ Kotlin JSON schema, platform channel contracts, and native overlay/gesture invariants.

---

## Roadmap (Phase 2)

- `MediaProjection` foreground screen capture + native image/color template matching.
- `NotificationListenerService` rule-based triggers.
- Scheduled task execution (`AlarmManager`) and home-screen shortcuts.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
