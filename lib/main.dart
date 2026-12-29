// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'data/script_repository.dart';
import 'l10n/app_strings.dart';
import 'models/click_script.dart';
import 'screens/automation_screen.dart';
import 'screens/home_screen.dart';
import 'screens/logs_screen.dart';
import 'screens/permissions_screen.dart';
import 'screens/settings_screen.dart';
import 'services/pulsetap_bridge.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    PulseTapApp(
      store: SqliteScriptRepository(),
      bridge: PulseTapBridge(),
    ),
  );
}

class PulseTapApp extends StatefulWidget {
  const PulseTapApp({
    super.key,
    required this.store,
    required this.bridge,
  });

  final ScriptStore store;
  final PulseTapBridge bridge;

  @override
  State<PulseTapApp> createState() => _PulseTapAppState();
}

class _PulseTapAppState extends State<PulseTapApp> {
  AppSettings _settings = const AppSettings();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final loaded = await widget.store.loadSettings();
    if (mounted) setState(() => _settings = loaded);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.resolve(_settings.localeCode);

    return AppStringsScope(
      strings: strings,
      child: MaterialApp(
        title: strings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        home: AppShell(
          store: widget.store,
          bridge: widget.bridge,
          settings: _settings,
          onSettingsChanged: (updated) {
            setState(() => _settings = updated);
          },
        ),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.store,
    required this.bridge,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ScriptStore store;
  final PulseTapBridge bridge;
  final AppSettings settings;
  final ValueChanged<AppSettings> onSettingsChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tabIndex = 0;

  void _openTab(int index) {
    setState(() => _tabIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    final pages = [
      HomeScreen(
        store: widget.store,
        bridge: widget.bridge,
        settings: widget.settings,
        onOpenPermissions: () => _openTab(3),
      ),
      AutomationScreen(
        store: widget.store,
        bridge: widget.bridge,
      ),
      LogsScreen(store: widget.store),
      PermissionsScreen(bridge: widget.bridge),
      SettingsScreen(
        initialSettings: widget.settings,
        store: widget.store,
        onSettingsChanged: widget.onSettingsChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: _openTab,
          height: 68,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.bolt_outlined),
              selectedIcon: const Icon(Icons.bolt_rounded),
              label: s.navScripts,
            ),
            NavigationDestination(
              icon: const Icon(Icons.auto_awesome_outlined),
              selectedIcon: const Icon(Icons.auto_awesome_rounded),
              label: s.navTriggers,
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long_rounded),
              label: s.navLogs,
            ),
            NavigationDestination(
              icon: const Icon(Icons.shield_outlined),
              selectedIcon: const Icon(Icons.shield_rounded),
              label: s.navAccess,
            ),
            NavigationDestination(
              icon: const Icon(Icons.tune_outlined),
              selectedIcon: const Icon(Icons.tune_rounded),
              label: s.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
