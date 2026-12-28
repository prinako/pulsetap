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
      const PermissionStatus(accessibility: true, overlay: true);

  @override
  Future<ServiceState> getServiceState() async =>
      const ServiceState(accessibilityConnected: true);
}

void main() {
  testWidgets('PulseTap renders HomeScreen and switches to pt-BR live', (
    tester,
  ) async {
    final store = InMemoryScriptRepository();
    await store.saveSettings(const AppSettings(localeCode: 'en_US'));
    await store.saveScript(
      const ClickScript(
        id: 's1',
        name: 'Daily Check-In',
        steps: [ClickStep(id: 't1', x: 100, y: 200)],
        updatedAtMs: 1,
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
    expect(find.text('Single Target'), findsOneWidget);
    expect(find.text('Multi Target'), findsOneWidget);
    expect(find.text('Daily Check-In'), findsOneWidget);
    expect(find.text('Saved Scripts (1)'), findsOneWidget);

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
}
