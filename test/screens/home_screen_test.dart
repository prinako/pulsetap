import 'package:pulsetap/data/script_repository.dart';
import 'package:pulsetap/main.dart';
import 'package:pulsetap/models/click_script.dart';
import 'package:pulsetap/services/pulsetap_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBridge extends PulseTapBridge {
  @override
  Stream<BridgeEvent> get events => const Stream.empty();

  @override
  Future<PermissionStatus> checkPermissions() async =>
      const PermissionStatus(
        accessibility: true,
        overlay: true,
        notificationListener: true,
        exactAlarm: true,
      );

  @override
  Future<ServiceState> getServiceState() async =>
      const ServiceState(accessibilityConnected: true);

  @override
  Future<void> syncScripts(List<ClickScript> scripts) async {}

  @override
  Future<void> syncNotificationRules(List<NotificationRule> rules) async {}

  @override
  Future<void> syncSchedules(List<ScheduledTask> schedules) async {}
}

void main() {
  testWidgets(
      'PulseTap renders folders, Triggers tab, and switches to pt-BR live', (
    tester,
  ) async {
    final store = InMemoryScriptRepository();
    await store.saveSettings(const AppSettings(localeCode: 'en_US'));
    await store.saveScript(
      const ClickScript(
        id: 's1',
        name: 'Daily Check-In',
        folder: 'Games',
        steps: [ClickStep(id: 't1', x: 100, y: 200)],
        updatedAtMs: 1,
      ),
    );
    await store.saveNotificationRule(
      const NotificationRule(
        id: 'r1',
        name: 'Match Ready',
        scriptId: 's1',
      ),
    );

    await tester.pumpWidget(
      PulseTapApp(
        store: store,
        bridge: _FakeBridge(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PulseTap'), findsOneWidget);
    expect(find.text('Engine Ready'), findsOneWidget);
    expect(find.text('Daily Check-In'), findsOneWidget);
    expect(find.text('Games'), findsWidgets);

    // Open Triggers tab and verify Notification rule renders
    await tester.tap(find.text('Triggers'));
    await tester.pumpAndSettle();
    expect(find.text('Triggers & Schedules'), findsOneWidget);
    expect(find.text('Match Ready'), findsOneWidget);

    // Switch to Settings and toggle Português (BR)
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Overlay Marker Preview'), findsOneWidget);

    await tester.tap(find.text('Português (BR)'));
    await tester.pumpAndSettle();
    expect(find.text('Ajustes'), findsWidgets);
    expect(find.text('Prévia dos Marcadores'), findsOneWidget);

    // Return to Scripts tab and verify Portuguese labels
    await tester.tap(find.text('Scripts'));
    await tester.pumpAndSettle();
    expect(find.text('Motor Pronto'), findsOneWidget);
    expect(find.text('Alvo Único'), findsOneWidget);
    expect(find.text('Scripts Salvos (1)'), findsOneWidget);
  });

  testWidgets('PermissionsScreen shows Accessibility disclosure before opening settings', (
    tester,
  ) async {
    var openedSettings = false;
    final bridge = _DisclosureTestBridge(onOpenA11y: () => openedSettings = true);
    final store = InMemoryScriptRepository();
    await store.saveSettings(const AppSettings(localeCode: 'en_US'));

    await tester.pumpWidget(PulseTapApp(store: store, bridge: bridge));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Access'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enable').first);
    await tester.pumpAndSettle();

    expect(find.text('Accessibility Service Disclosure'), findsOneWidget);
    expect(openedSettings, isFalse);

    await tester.tap(find.text('Accept & Open Settings'));
    await tester.pumpAndSettle();
    expect(openedSettings, isTrue);
  });

  testWidgets('SettingsScreen links to in-app Privacy Policy screen', (
    tester,
  ) async {
    final store = InMemoryScriptRepository();
    await store.saveSettings(const AppSettings(localeCode: 'en_US'));

    await tester.pumpWidget(PulseTapApp(store: store, bridge: _FakeBridge()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Privacy Policy'), 200);
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(find.text('Public Webpage URL'), findsOneWidget);
    expect(
      find.text('https://prinako.github.io/pulsetap/privacy-policy.html'),
      findsOneWidget,
    );
  });
}

class _DisclosureTestBridge extends _FakeBridge {
  _DisclosureTestBridge({required this.onOpenA11y});
  final void Function() onOpenA11y;

  @override
  Future<PermissionStatus> checkPermissions() async => const PermissionStatus();

  @override
  Future<void> openAccessibilitySettings() async {
    onOpenA11y();
  }
}
