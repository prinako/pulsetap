---
name: flutter-fvm-workflow
description: >-
  Workflow for developing, localizing, testing, and building the PulseTap Flutter app
  using FVM, JDK 17, and the project's dark-slate design system. Use whenever editing
  Dart/Flutter code, adding UI strings, writing tests, or building APKs in this repo.
---

# PulseTap Flutter + FVM Workflow

Follow these project-specific conventions when working on Flutter code in `pulsetap/`.

## 1. Always Use FVM

This repository pins its Flutter SDK in `.fvmrc`. Never invoke a bare `flutter` or `dart` command when `fvm` is available:

```bash
fvm flutter pub get
fvm flutter analyze
fvm flutter test
```

## 2. Android Gradle Builds Require JDK 17

If the host default JDK is newer (e.g., OpenJDK 27), explicitly pass JDK 17 when building Android artifacts:

```bash
JAVA_HOME=/usr/lib/jvm/java-17-openjdk fvm flutter build apk --debug
```

## 3. UI & Localization Conventions

- **Theme:** Reuse tokens from `lib/theme/app_theme.dart` (`AppColors.canvas`, `AppColors.surface`, `AppColors.primary`, `AppColors.accent`, etc.) instead of hardcoding ad-hoc colors.
- **Bilingual Strings (`en-US` and `pt-BR`):** Every user-facing string must be added to `lib/l10n/app_strings.dart` in **both** `AppStrings.enUs` and `AppStrings.ptBr`, and read via `AppStringsScope.of(context)`. Do not hardcode English-only copy in widgets.
- **Flutter 3.50+ Deprecations:**
  - Use `ReorderableListView`'s `onReorderItem` (not `onReorder`).
  - Keep `// ignore: deprecated_member_use` on `package:flutter/material.dart` imports until migrating to `package:material_ui`.
- **Database & Settings:** Persist scripts/logs through `ScriptStore` (`lib/data/script_repository.dart`, SQLite DB `pulsetap.db`) and preferences via `AppSettings`.

## 4. Testing Pattern

Widget tests must not depend on native SQLite or live Android platform channels:

- Inject `InMemoryScriptRepository()` as the `ScriptStore`.
- Subclass `PulseTapBridge` with a lightweight fake returning `const Stream.empty()` for `events` and deterministic `PermissionStatus` / `ServiceState` values.
- For UI changes affecting localized text, verify both `en_US` and live switching to `pt_BR` in `test/screens/home_screen_test.dart`.

## 5. Verification Checklist

Before finishing any Flutter change, run and confirm all three succeed:

1. `fvm flutter analyze` — must report `No issues found!`
2. `fvm flutter test` — all unit, bridge, and widget tests must pass
3. `JAVA_HOME=/usr/lib/jvm/java-17-openjdk fvm flutter build apk --debug` — when touching `pubspec.yaml`, assets, or Android files
