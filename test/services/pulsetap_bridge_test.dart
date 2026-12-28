import 'package:pulsetap/models/click_script.dart';
import 'package:pulsetap/services/pulsetap_bridge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const controlChannel = MethodChannel('com.pulsetap.app/control');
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
          };
        case 'showOverlay':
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

  test('checkPermissions parses native map', () async {
    final bridge = PulseTapBridge(controlChannel: controlChannel);
    final perms = await bridge.checkPermissions();

    expect(perms.accessibility, isTrue);
    expect(perms.overlay, isTrue);
    expect(perms.notifications, isFalse);
    expect(perms.batteryOptimizationIgnored, isTrue);
    expect(perms.isCoreReady, isTrue);
  });

  test('showOverlay serializes scriptJson argument', () async {
    final bridge = PulseTapBridge(controlChannel: controlChannel);
    const script = ClickScript(
      id: 'id-1',
      name: 'Test',
      steps: [ClickStep(id: 't1', x: 100, y: 200)],
      updatedAtMs: 1,
    );

    await bridge.showOverlay(script);

    expect(calls.length, 1);
    expect(calls.first.method, 'showOverlay');
    final args = calls.first.arguments as Map<dynamic, dynamic>;
    final decoded = ClickScript.fromJsonString(args['scriptJson'] as String);
    expect(decoded.id, 'id-1');
    expect(decoded.steps.first.x, 100);
  });
}
