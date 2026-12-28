import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/click_script.dart';

sealed class BridgeEvent {
  const BridgeEvent();
}

class ServiceStateBridgeEvent extends BridgeEvent {
  const ServiceStateBridgeEvent(this.state);
  final ServiceState state;
}

class ScriptUpdatedBridgeEvent extends BridgeEvent {
  const ScriptUpdatedBridgeEvent(this.script);
  final ClickScript script;
}

class ExecutionLogBridgeEvent extends BridgeEvent {
  const ExecutionLogBridgeEvent(this.entry);
  final ExecutionLogEntry entry;
}

class PulseTapBridge {
  PulseTapBridge({
    MethodChannel? controlChannel,
    EventChannel? eventChannel,
  })  : _controlChannel =
            controlChannel ?? const MethodChannel('com.pulsetap.app/control'),
        _eventChannel =
            eventChannel ?? const EventChannel('com.pulsetap.app/events');

  final MethodChannel _controlChannel;
  final EventChannel _eventChannel;

  Stream<BridgeEvent>? _events;

  Stream<BridgeEvent> get events {
    _events ??= _eventChannel.receiveBroadcastStream().map((dynamic raw) {
      if (raw is! String) {
        return const ServiceStateBridgeEvent(ServiceState());
      }
      final envelope = jsonDecode(raw) as Map<String, dynamic>;
      final type = envelope['type'] as String? ?? '';
      final timestampMs =
          (envelope['timestampMs'] as num?)?.toInt() ??
              DateTime.now().millisecondsSinceEpoch;
      final payload =
          (envelope['payload'] as Map<String, dynamic>?) ?? const {};

      switch (type) {
        case 'service_state':
          return ServiceStateBridgeEvent(ServiceState.fromJson(payload));
        case 'script_updated':
          return ScriptUpdatedBridgeEvent(ClickScript.fromJson(payload));
        case 'execution_log':
          return ExecutionLogBridgeEvent(
            ExecutionLogEntry(
              timestampMs: timestampMs,
              level: (payload['level'] as String?) ?? 'info',
              message: (payload['message'] as String?) ?? '',
              scriptId: (payload['scriptId'] as String?) ?? '',
              scriptName: (payload['scriptName'] as String?) ?? '',
            ),
          );
        default:
          return const ServiceStateBridgeEvent(ServiceState());
      }
    }).asBroadcastStream();
    return _events!;
  }

  Future<PermissionStatus> checkPermissions() async {
    try {
      final result =
          await _controlChannel.invokeMethod<Map<dynamic, dynamic>>('checkPermissions');
      return PermissionStatus.fromMap(result);
    } on PlatformException {
      return const PermissionStatus();
    } on MissingPluginException {
      return const PermissionStatus();
    }
  }

  Future<void> openAccessibilitySettings() async {
    await _invokeVoid('openAccessibilitySettings');
  }

  Future<void> openOverlaySettings() async {
    await _invokeVoid('openOverlaySettings');
  }

  Future<void> requestNotificationPermission() async {
    await _invokeVoid('requestNotificationPermission');
  }

  Future<void> requestIgnoreBatteryOptimization() async {
    await _invokeVoid('requestIgnoreBatteryOptimization');
  }

  Future<void> showOverlay(ClickScript script) async {
    await _controlChannel.invokeMethod<bool>('showOverlay', {
      'scriptJson': script.toJsonString(),
    });
  }

  Future<void> hideOverlay() async {
    await _invokeVoid('hideOverlay');
  }

  Future<void> startExecution() async {
    await _invokeVoid('startExecution');
  }

  Future<void> pauseExecution() async {
    await _invokeVoid('pauseExecution');
  }

  Future<void> stopExecution() async {
    await _invokeVoid('stopExecution');
  }

  Future<ClickScript?> getCurrentScript() async {
    try {
      final raw = await _controlChannel.invokeMethod<String>('getCurrentScript');
      if (raw == null || raw.isEmpty) return null;
      return ClickScript.fromJsonString(raw);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<ServiceState> getServiceState() async {
    try {
      final raw = await _controlChannel.invokeMethod<String>('getServiceState');
      if (raw == null || raw.isEmpty) return const ServiceState();
      return ServiceState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on PlatformException {
      return const ServiceState();
    } on MissingPluginException {
      return const ServiceState();
    }
  }

  Future<void> _invokeVoid(String method) async {
    try {
      await _controlChannel.invokeMethod<dynamic>(method);
    } on MissingPluginException {
      // Safe no-op in non-Android test environments
    }
  }
}
