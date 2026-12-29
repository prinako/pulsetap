import 'dart:convert';

enum StepType {
  tap('tap'),
  swipe('swipe'),
  pinch('pinch'),
  colorMatch('color_match'),
  imageMatch('image_match');

  const StepType(this.wireValue);
  final String wireValue;

  static StepType fromWire(String? value) {
    return StepType.values.firstWhere(
      (e) => e.wireValue == value,
      orElse: () => StepType.tap,
    );
  }
}

enum MissAction {
  wait('wait'),
  skip('skip'),
  jump('jump'),
  stop('stop');

  const MissAction(this.wireValue);
  final String wireValue;

  static MissAction fromWire(String? value) {
    return MissAction.values.firstWhere(
      (e) => e.wireValue == value,
      orElse: () => MissAction.skip,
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
    this.targetColorArgb,
    this.colorTolerance = 20,
    this.templateImagePath = '',
    this.matchThreshold = 0.85,
    this.timeoutMs = 5000,
    this.onMatchStepIndex,
    this.onMissAction = MissAction.skip,
    this.onMissStepIndex,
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
  final int? targetColorArgb;
  final int colorTolerance;
  final String templateImagePath;
  final double matchThreshold;
  final int timeoutMs;
  final int? onMatchStepIndex;
  final MissAction onMissAction;
  final int? onMissStepIndex;

  bool get requiresVision =>
      type == StepType.colorMatch || type == StepType.imageMatch;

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
    int? targetColorArgb,
    bool clearTargetColor = false,
    int? colorTolerance,
    String? templateImagePath,
    double? matchThreshold,
    int? timeoutMs,
    int? onMatchStepIndex,
    bool clearOnMatchStep = false,
    MissAction? onMissAction,
    int? onMissStepIndex,
    bool clearOnMissStep = false,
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
      targetColorArgb:
          clearTargetColor ? null : (targetColorArgb ?? this.targetColorArgb),
      colorTolerance: colorTolerance ?? this.colorTolerance,
      templateImagePath: templateImagePath ?? this.templateImagePath,
      matchThreshold: matchThreshold ?? this.matchThreshold,
      timeoutMs: timeoutMs ?? this.timeoutMs,
      onMatchStepIndex: clearOnMatchStep
          ? null
          : (onMatchStepIndex ?? this.onMatchStepIndex),
      onMissAction: onMissAction ?? this.onMissAction,
      onMissStepIndex:
          clearOnMissStep ? null : (onMissStepIndex ?? this.onMissStepIndex),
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
        if (targetColorArgb != null) 'targetColorArgb': targetColorArgb,
        'colorTolerance': colorTolerance,
        'templateImagePath': templateImagePath,
        'matchThreshold': matchThreshold,
        'timeoutMs': timeoutMs,
        if (onMatchStepIndex != null) 'onMatchStepIndex': onMatchStepIndex,
        'onMissAction': onMissAction.wireValue,
        if (onMissStepIndex != null) 'onMissStepIndex': onMissStepIndex,
      };

  factory ClickStep.fromJson(Map<String, dynamic> json) {
    return ClickStep(
      id: (json['id'] as String?) ?? '',
      type: StepType.fromWire(json['type'] as String?),
      x: (json['x'] as num?)?.toDouble() ?? 500,
      y: (json['y'] as num?)?.toDouble() ?? 800,
      endX: (json['endX'] as num?)?.toDouble() ?? 500,
      endY: (json['endY'] as num?)?.toDouble() ?? 400,
      delayAfterMs:
          ((json['delayAfterMs'] as num?)?.toInt() ?? 300).clamp(10, 3600000),
      durationMs: ((json['durationMs'] as num?)?.toInt() ?? 50).clamp(1, 60000),
      randomRadiusPx:
          ((json['randomRadiusPx'] as num?)?.toDouble() ?? 0).clamp(0, 200),
      repeatCount:
          ((json['repeatCount'] as num?)?.toInt() ?? 1).clamp(1, 9999),
      targetColorArgb: (json['targetColorArgb'] as num?)?.toInt(),
      colorTolerance:
          ((json['colorTolerance'] as num?)?.toInt() ?? 20).clamp(0, 255),
      templateImagePath: (json['templateImagePath'] as String?) ?? '',
      matchThreshold:
          ((json['matchThreshold'] as num?)?.toDouble() ?? 0.85).clamp(0.3, 0.99),
      timeoutMs:
          ((json['timeoutMs'] as num?)?.toInt() ?? 5000).clamp(200, 120000),
      onMatchStepIndex: (json['onMatchStepIndex'] as num?)?.toInt(),
      onMissAction: MissAction.fromWire(json['onMissAction'] as String?),
      onMissStepIndex: (json['onMissStepIndex'] as num?)?.toInt(),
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
      maxCycles:
          ((json['maxCycles'] as num?)?.toInt() ?? 10).clamp(1, 1000000),
      maxDurationMs: ((json['maxDurationMs'] as num?)?.toInt() ?? 60000)
          .clamp(1000, 86400000),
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
    this.folder = '',
    this.overlayBarX = -1,
    this.overlayBarY = -1,
    required this.updatedAtMs,
  });

  final String id;
  final String name;
  final ScriptMode mode;
  final List<ClickStep> steps;
  final StopCondition stopCondition;
  final int markerSizeDp;
  final double markerOpacity;
  final String folder;
  final int overlayBarX;
  final int overlayBarY;
  final int updatedAtMs;

  bool get requiresVision => steps.any((s) => s.requiresVision);

  ClickScript copyWith({
    String? id,
    String? name,
    ScriptMode? mode,
    List<ClickStep>? steps,
    StopCondition? stopCondition,
    int? markerSizeDp,
    double? markerOpacity,
    String? folder,
    int? overlayBarX,
    int? overlayBarY,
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
      folder: folder ?? this.folder,
      overlayBarX: overlayBarX ?? this.overlayBarX,
      overlayBarY: overlayBarY ?? this.overlayBarY,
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
        'folder': folder,
        'overlayBarX': overlayBarX,
        'overlayBarY': overlayBarY,
        'updatedAtMs': updatedAtMs,
      };

  String toJsonString() => jsonEncode(toJson());

  String toPrettyJsonString() =>
      const JsonEncoder.withIndent('  ').convert(toJson());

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
      markerSizeDp:
          ((json['markerSizeDp'] as num?)?.toInt() ?? 44).clamp(28, 72),
      markerOpacity:
          ((json['markerOpacity'] as num?)?.toDouble() ?? 0.85).clamp(0.3, 1.0),
      folder: ((json['folder'] as String?) ?? '').trim(),
      overlayBarX: (json['overlayBarX'] as num?)?.toInt() ?? -1,
      overlayBarY: (json['overlayBarY'] as num?)?.toInt() ?? -1,
      updatedAtMs: (json['updatedAtMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }

  factory ClickScript.fromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object for ClickScript');
    }
    return ClickScript.fromJson(decoded);
  }
}

class NotificationRule {
  const NotificationRule({
    required this.id,
    required this.name,
    this.enabled = true,
    this.packageFilter = '',
    this.titleContains = '',
    this.textContains = '',
    required this.scriptId,
    this.cooldownMs = 5000,
  });

  final String id;
  final String name;
  final bool enabled;
  final String packageFilter;
  final String titleContains;
  final String textContains;
  final String scriptId;
  final int cooldownMs;

  NotificationRule copyWith({
    String? id,
    String? name,
    bool? enabled,
    String? packageFilter,
    String? titleContains,
    String? textContains,
    String? scriptId,
    int? cooldownMs,
  }) {
    return NotificationRule(
      id: id ?? this.id,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      packageFilter: packageFilter ?? this.packageFilter,
      titleContains: titleContains ?? this.titleContains,
      textContains: textContains ?? this.textContains,
      scriptId: scriptId ?? this.scriptId,
      cooldownMs: cooldownMs ?? this.cooldownMs,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'enabled': enabled,
        'packageFilter': packageFilter,
        'titleContains': titleContains,
        'textContains': textContains,
        'scriptId': scriptId,
        'cooldownMs': cooldownMs,
      };

  factory NotificationRule.fromJson(Map<String, dynamic> json) {
    return NotificationRule(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Rule',
      enabled: json['enabled'] != false,
      packageFilter: (json['packageFilter'] as String?) ?? '',
      titleContains: (json['titleContains'] as String?) ?? '',
      textContains: (json['textContains'] as String?) ?? '',
      scriptId: (json['scriptId'] as String?) ?? '',
      cooldownMs:
          ((json['cooldownMs'] as num?)?.toInt() ?? 5000).clamp(500, 3600000),
    );
  }
}

class ScheduledTask {
  const ScheduledTask({
    required this.id,
    required this.name,
    this.enabled = true,
    required this.scriptId,
    this.hour = 9,
    this.minute = 0,
    this.daysMask = 0,
    this.autoStart = true,
  });

  final String id;
  final String name;
  final bool enabled;
  final String scriptId;
  final int hour;
  final int minute;
  final int daysMask;
  final bool autoStart;

  ScheduledTask copyWith({
    String? id,
    String? name,
    bool? enabled,
    String? scriptId,
    int? hour,
    int? minute,
    int? daysMask,
    bool? autoStart,
  }) {
    return ScheduledTask(
      id: id ?? this.id,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      scriptId: scriptId ?? this.scriptId,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      daysMask: daysMask ?? this.daysMask,
      autoStart: autoStart ?? this.autoStart,
    );
  }

  String get formattedTime =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'enabled': enabled,
        'scriptId': scriptId,
        'hour': hour,
        'minute': minute,
        'daysMask': daysMask,
        'autoStart': autoStart,
      };

  factory ScheduledTask.fromJson(Map<String, dynamic> json) {
    return ScheduledTask(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Schedule',
      enabled: json['enabled'] != false,
      scriptId: (json['scriptId'] as String?) ?? '',
      hour: ((json['hour'] as num?)?.toInt() ?? 9).clamp(0, 23),
      minute: ((json['minute'] as num?)?.toInt() ?? 0).clamp(0, 59),
      daysMask: ((json['daysMask'] as num?)?.toInt() ?? 0).clamp(0, 127),
      autoStart: json['autoStart'] != false,
    );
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
      defaultSwipeDurationMs:
          defaultSwipeDurationMs ?? this.defaultSwipeDurationMs,
      defaultRandomRadiusPx:
          defaultRandomRadiusPx ?? this.defaultRandomRadiusPx,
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
    this.notificationListener = false,
    this.exactAlarm = false,
    this.screenCaptureActive = false,
  });

  final bool accessibility;
  final bool overlay;
  final bool notifications;
  final bool batteryOptimizationIgnored;
  final bool notificationListener;
  final bool exactAlarm;
  final bool screenCaptureActive;

  bool get isCoreReady => accessibility;

  factory PermissionStatus.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return const PermissionStatus();
    return PermissionStatus(
      accessibility: map['accessibility'] == true,
      overlay: map['overlay'] == true,
      notifications: map['notifications'] == true,
      batteryOptimizationIgnored: map['batteryOptimizationIgnored'] == true,
      notificationListener: map['notificationListener'] == true,
      exactAlarm: map['exactAlarm'] == true,
      screenCaptureActive: map['screenCaptureActive'] == true,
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
