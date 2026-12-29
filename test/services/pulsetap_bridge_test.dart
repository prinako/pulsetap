import 'package:pulsetap/models/click_script.dart';
import 'package:pulsetap/services/pulsetap_bridge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const controlChannel = MethodChannel('online.prinako.pulsetap.app/control');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(controlChannel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'checkPermissions':
          return {
            'accessibility': true,
            'overlay': true,
            'notifications': false,
            'batteryOptimizationIgnored': true,
            'notificationListener': true,
            'exactAlarm': true,
            'screenCaptureActive': false,
          };
        case 'showOverlay':
        case 'syncScripts':
        case 'syncNotificationRules':
        case 'syncSchedules':
        case 'pinScriptShortcut':
        case 'requestScreenCapture':
          return true;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(controlChannel, null);
  });

  test('checkPermissions parses Phase 1 + Phase 2 flags', () async {
    final bridge = PulseTapBridge(controlChannel: controlChannel);
    final perms = await bridge.checkPermissions();

    expect(perms.accessibility, isTrue);
    expect(perms.overlay, isTrue);
    expect(perms.notifications, isFalse);
    expect(perms.batteryOptimizationIgnored, isTrue);
    expect(perms.notificationListener, isTrue);
    expect(perms.exactAlarm, isTrue);
    expect(perms.screenCaptureActive, isFalse);
  });

  test('showOverlay, sync rules/schedules, and pinScriptShortcut work',
      () async {
    final bridge = PulseTapBridge(controlChannel: controlChannel);
    const script = ClickScript(
      id: 'id-1',
      name: 'Test',
      steps: [ClickStep(id: 't1', x: 100, y: 200)],
      updatedAtMs: 1,
    );

    await bridge.showOverlay(script);
    await bridge.syncNotificationRules(const [
      NotificationRule(id: 'r1', name: 'R', scriptId: 'id-1'),
    ]);
    await bridge.syncSchedules(const [
      ScheduledTask(id: 's1', name: 'S', scriptId: 'id-1'),
    ]);
    final pinned = await bridge.pinScriptShortcut(script);

    expect(pinned, isTrue);
    expect(
      calls.map((c) => c.method).toList(),
      [
        'showOverlay',
        'syncNotificationRules',
        'syncSchedules',
        'pinScriptShortcut',
      ],
    );
  });
}
