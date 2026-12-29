---
name: flutter-android-platform-bridge
description: >-
  Guide for extending PulseTap's Flutter-to-Android Kotlin platform channels,
  JSON script schema, AccessibilityService gesture runner, and WindowManager overlay.
  Use when modifying MethodChannel/EventChannel methods, ClickScript fields,
  GestureRunner, OverlayController, or AndroidManifest permissions.
---

# PulseTap Flutter ↔ Android Platform Bridge

PulseTap delegates privileged Android automation (gesture injection and floating overlays) to native Kotlin code under `android/app/src/main/kotlin/online/prinako/pulsetap/app/`.

## 1. Channel Contract

Keep channel names and method signatures identical on both sides:

- **Control MethodChannel:** `online.prinako.pulsetap.app/control`
  - Dart: `lib/services/pulsetap_bridge.dart`
  - Kotlin: `android/app/src/main/kotlin/online/prinako/pulsetap/app/MainActivity.kt`
- **Event EventChannel:** `online.prinako.pulsetap.app/events`
  - Dart: `PulseTapBridge.events` (`ServiceStateBridgeEvent`, `ScriptUpdatedBridgeEvent`, `ExecutionLogBridgeEvent`)
  - Kotlin: `ServiceEventBus.emit(type, payload)` (always posts on `Looper.getMainLooper()`)

## 2. Keep JSON Schemas in Lockstep

Whenever you add or rename a field on `ClickScript`, `ClickStep`, or `StopCondition`:

1. Update Dart serialization in `lib/models/click_script.dart` (`toJson` / `fromJson`).
2. Update Kotlin serialization in `android/app/src/main/kotlin/online/prinako/pulsetap/app/models/NativeScriptModels.kt`.
3. Keep `type` discriminators extensible (`"tap"`, `"swipe"`, future `"image_match"` / `"color_match"`) and provide safe defaults in `fromJson` so older saved SQLite scripts never crash on load.
4. Add or update a round-trip test in `test/models/click_script_test.dart` and channel mock test in `test/services/pulsetap_bridge_test.dart`.

## 3. Critical Android Runtime Invariants

- **Touch Pass-Through While Running:** In `OverlayController.kt`, target marker views **must** set `WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE` whenever `GestureRunner` is actively running, and clear it when paused/stopped. Otherwise injected gestures will hit the marker view instead of the target app.
- **Sequential Gesture Dispatch:** `GestureRunner.kt` awaits `AccessibilityService.dispatchGesture` via `suspendCancellableCoroutine` and `GestureResultCallback` so strokes never overlap. Always clamp coordinates to `[0, screenWidth - 1]` / `[0, screenHeight - 1]` and durations to `>= 1L`.
- **Safe Teardown:** Wrap all `WindowManager.addView` / `updateViewLayout` / `removeView` calls in `try/catch` on the main thread, and always clean up overlays in `PulseTapAccessibilityService.onUnbind` and `onDestroy`.
- **Localized Service Labels:** When changing Android manifest strings, update both `android/app/src/main/res/values/strings.xml` and `android/app/src/main/res/values-pt-rBR/strings.xml`.

## 4. Verification

After any Dart ↔ Kotlin bridge or native change:

1. `fvm flutter analyze && fvm flutter test`
2. `JAVA_HOME=/usr/lib/jvm/java-17-openjdk fvm flutter build apk --debug`
