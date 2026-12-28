import 'dart:convert';

enum StepType {
  tap('tap'),
  swipe('swipe');

  const StepType(this.wireValue);
  final String wireValue;

  static StepType fromWire(String? value) {
    return StepType.values.firstWhere(
      (e) => e.wireValue == value,
      orElse: () => StepType.tap,
    );
  }
}

class ClickStep {
  const ClickStep({
    required this.id,
    this.type = StepType.tap,
    this.x = 500,
    this.y = 800,
    this.endX = 500,
    this.endY = 400,
    this.delayAfterMs = 300,
    this.durationMs = 50,
    this.randomRadiusPx = 0,
    this.repeatCount = 1,
  });

  final String id;
  final StepType type;
  final double x;
  final double y;
  final double endX;
  final double endY;
  final int delayAfterMs;
  final int durationMs;
  final double randomRadiusPx;
  final int repeatCount;

  ClickStep copyWith({
    String? id,
    StepType? type,
    double? x,
    double? y,
    double? endX,
    double? endY,
    int? delayAfterMs,
    int? durationMs,
    double? randomRadiusPx,
    int? repeatCount,
  }) {
    return ClickStep(
      id: id ?? this.id,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      endX: endX ?? this.endX,
      endY: endY ?? this.endY,
      delayAfterMs: delayAfterMs ?? this.delayAfterMs,
      durationMs: durationMs ?? this.durationMs,
      randomRadiusPx: randomRadiusPx ?? this.randomRadiusPx,
      repeatCount: repeatCount ?? this.repeatCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.wireValue,
        'x': x,
        'y': y,
        'endX': endX,
        'endY': endY,
        'delayAfterMs': delayAfterMs,
        'durationMs': durationMs,
        'randomRadiusPx': randomRadiusPx,
        'repeatCount': repeatCount,
      };

  factory ClickStep.fromJson(Map<String, dynamic> json) {
    return ClickStep(
      id: (json['id'] as String?) ?? '',
      type: StepType.fromWire(json['type'] as String?),
      x: (json['x'] as num?)?.toDouble() ?? 500,
      y: (json['y'] as num?)?.toDouble() ?? 800,
      endX: (json['endX'] as num?)?.toDouble() ?? 500,
      endY: (json['endY'] as num?)?.toDouble() ?? 400,
      delayAfterMs: ((json['delayAfterMs'] as num?)?.toInt() ?? 300).clamp(10, 3600000),
      durationMs: ((json['durationMs'] as num?)?.toInt() ?? 50).clamp(1, 60000),
      randomRadiusPx: ((json['randomRadiusPx'] as num?)?.toDouble() ?? 0).clamp(0, 200),
      repeatCount: ((json['repeatCount'] as num?)?.toInt() ?? 1).clamp(1, 9999),
    );
  }
}

enum StopMode {
  infinite('infinite'),
  cycles('cycles'),
  durationMs('duration_ms');

  const StopMode(this.wireValue);
  final String wireValue;

  static StopMode fromWire(String? value) {
    return StopMode.values.firstWhere(
      (e) => e.wireValue == value,
      orElse: () => StopMode.infinite,
    );
  }
}

class StopCondition {
  const StopCondition({
    this.mode = StopMode.infinite,
    this.maxCycles = 10,
    this.maxDurationMs = 60000,
  });

  final StopMode mode;
  final int maxCycles;
  final int maxDurationMs;

  StopCondition copyWith({
    StopMode? mode,
    int? maxCycles,
    int? maxDurationMs,
  }) {
    return StopCondition(
      mode: mode ?? this.mode,
      maxCycles: maxCycles ?? this.maxCycles,
      maxDurationMs: maxDurationMs ?? this.maxDurationMs,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.wireValue,
        'maxCycles': maxCycles,
        'maxDurationMs': maxDurationMs,
      };

  factory StopCondition.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const StopCondition();
    return StopCondition(
      mode: StopMode.fromWire(json['mode'] as String?),
      maxCycles: ((json['maxCycles'] as num?)?.toInt() ?? 10).clamp(1, 1000000),
      maxDurationMs: ((json['maxDurationMs'] as num?)?.toInt() ?? 60000).clamp(1000, 86400000),
    );
  }
}

enum ScriptMode {
  single('single'),
  multi('multi');

  const ScriptMode(this.wireValue);
  final String wireValue;

  static ScriptMode fromWire(String? value) {
    return ScriptMode.values.firstWhere(
      (e) => e.wireValue == value,
      orElse: () => ScriptMode.multi,
    );
  }
}

class ClickScript {
  const ClickScript({
    required this.id,
    required this.name,
    this.mode = ScriptMode.multi,
    required this.steps,
    this.stopCondition = const StopCondition(),
    this.markerSizeDp = 44,
    this.markerOpacity = 0.85,
    required this.updatedAtMs,
  });

  final String id;
  final String name;
  final ScriptMode mode;
  final List<ClickStep> steps;
  final StopCondition stopCondition;
  final int markerSizeDp;
  final double markerOpacity;
  final int updatedAtMs;

  ClickScript copyWith({
    String? id,
    String? name,
    ScriptMode? mode,
    List<ClickStep>? steps,
    StopCondition? stopCondition,
    int? markerSizeDp,
    double? markerOpacity,
    int? updatedAtMs,
  }) {
    return ClickScript(
      id: id ?? this.id,
      name: name ?? this.name,
      mode: mode ?? this.mode,
      steps: steps ?? this.steps,
      stopCondition: stopCondition ?? this.stopCondition,
      markerSizeDp: markerSizeDp ?? this.markerSizeDp,
      markerOpacity: markerOpacity ?? this.markerOpacity,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mode': mode.wireValue,
        'steps': steps.map((s) => s.toJson()).toList(),
        'stopCondition': stopCondition.toJson(),
        'markerSizeDp': markerSizeDp,
        'markerOpacity': markerOpacity,
        'updatedAtMs': updatedAtMs,
      };

  String toJsonString() => jsonEncode(toJson());

  factory ClickScript.fromJson(Map<String, dynamic> json) {
    final rawSteps = (json['steps'] as List<dynamic>?) ?? const [];
    return ClickScript(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Untitled Script',
      mode: ScriptMode.fromWire(json['mode'] as String?),
      steps: rawSteps
          .whereType<Map<String, dynamic>>()
          .map(ClickStep.fromJson)
          .toList(),
      stopCondition: StopCondition.fromJson(
        json['stopCondition'] as Map<String, dynamic>?,
      ),
      markerSizeDp: ((json['markerSizeDp'] as num?)?.toInt() ?? 44).clamp(28, 72),
      markerOpacity: ((json['markerOpacity'] as num?)?.toDouble() ?? 0.85).clamp(0.3, 1.0),
      updatedAtMs: (json['updatedAtMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }

  factory ClickScript.fromJsonString(String raw) {
    return ClickScript.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

class ExecutionLogEntry {
  const ExecutionLogEntry({
    this.id,
    required this.timestampMs,
    required this.level,
    required this.message,
    this.scriptId = '',
    this.scriptName = '',
  });

  final int? id;
  final int timestampMs;
  final String level;
  final String message;
  final String scriptId;
  final String scriptName;

  Map<String, dynamic> toDbMap() => {
        if (id != null) 'id': id,
        'timestamp_ms': timestampMs,
        'level': level,
        'message': message,
        'script_id': scriptId,
        'script_name': scriptName,
      };

  factory ExecutionLogEntry.fromDbMap(Map<String, dynamic> map) {
    return ExecutionLogEntry(
      id: map['id'] as int?,
      timestampMs: (map['timestamp_ms'] as num?)?.toInt() ?? 0,
      level: (map['level'] as String?) ?? 'info',
      message: (map['message'] as String?) ?? '',
      scriptId: (map['script_id'] as String?) ?? '',
      scriptName: (map['script_name'] as String?) ?? '',
    );
  }
}

class AppSettings {
  const AppSettings({
    this.defaultDelayMs = 300,
    this.defaultTapDurationMs = 50,
    this.defaultSwipeDurationMs = 300,
    this.defaultRandomRadiusPx = 0,
    this.markerSizeDp = 44,
    this.markerOpacity = 0.85,
    this.localeCode = 'system',
  });

  final int defaultDelayMs;
  final int defaultTapDurationMs;
  final int defaultSwipeDurationMs;
  final double defaultRandomRadiusPx;
  final int markerSizeDp;
  final double markerOpacity;
  final String localeCode;

  AppSettings copyWith({
    int? defaultDelayMs,
    int? defaultTapDurationMs,
    int? defaultSwipeDurationMs,
    double? defaultRandomRadiusPx,
    int? markerSizeDp,
    double? markerOpacity,
    String? localeCode,
  }) {
    return AppSettings(
      defaultDelayMs: defaultDelayMs ?? this.defaultDelayMs,
      defaultTapDurationMs: defaultTapDurationMs ?? this.defaultTapDurationMs,
      defaultSwipeDurationMs: defaultSwipeDurationMs ?? this.defaultSwipeDurationMs,
      defaultRandomRadiusPx: defaultRandomRadiusPx ?? this.defaultRandomRadiusPx,
      markerSizeDp: markerSizeDp ?? this.markerSizeDp,
      markerOpacity: markerOpacity ?? this.markerOpacity,
      localeCode: localeCode ?? this.localeCode,
    );
  }
}

class PermissionStatus {
  const PermissionStatus({
    this.accessibility = false,
    this.overlay = false,
    this.notifications = false,
    this.batteryOptimizationIgnored = false,
  });

  final bool accessibility;
  final bool overlay;
  final bool notifications;
  final bool batteryOptimizationIgnored;

  bool get isCoreReady => accessibility;

  factory PermissionStatus.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return const PermissionStatus();
    return PermissionStatus(
      accessibility: map['accessibility'] == true,
      overlay: map['overlay'] == true,
      notifications: map['notifications'] == true,
      batteryOptimizationIgnored: map['batteryOptimizationIgnored'] == true,
    );
  }
}

class ServiceState {
  const ServiceState({
    this.accessibilityConnected = false,
    this.overlayVisible = false,
    this.isRunning = false,
    this.isPaused = false,
    this.completedCycles = 0,
    this.activeStepIndex = -1,
  });

  final bool accessibilityConnected;
  final bool overlayVisible;
  final bool isRunning;
  final bool isPaused;
  final int completedCycles;
  final int activeStepIndex;

  factory ServiceState.fromJson(Map<String, dynamic> json) {
    return ServiceState(
      accessibilityConnected: json['accessibilityConnected'] == true,
      overlayVisible: json['overlayVisible'] == true,
      isRunning: json['isRunning'] == true,
      isPaused: json['isPaused'] == true,
      completedCycles: (json['completedCycles'] as num?)?.toInt() ?? 0,
      activeStepIndex: (json['activeStepIndex'] as num?)?.toInt() ?? -1,
    );
  }
}
