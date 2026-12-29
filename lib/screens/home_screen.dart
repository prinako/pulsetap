import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../data/script_repository.dart';
import '../l10n/app_strings.dart';
import '../models/click_script.dart';
import '../services/pulsetap_bridge.dart';
import '../theme/app_theme.dart';
import 'script_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.bridge,
    required this.settings,
    required this.onOpenPermissions,
  });

  final ScriptStore store;
  final PulseTapBridge bridge;
  final AppSettings settings;
  final VoidCallback onOpenPermissions;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _uuid = const Uuid();
  StreamSubscription<BridgeEvent>? _eventSub;

  List<ClickScript> _scripts = const [];
  String _selectedFolder = '';
  PermissionStatus _permissions = const PermissionStatus();
  ServiceState _serviceState = const ServiceState();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadInitial();
    _subscribeEvents();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _eventSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshStatus();
    }
  }

  void _subscribeEvents() {
    try {
      _eventSub = widget.bridge.events.listen(
        (event) async {
          if (!mounted) return;
          if (event is ServiceStateBridgeEvent) {
            setState(() => _serviceState = event.state);
          } else if (event is ScriptUpdatedBridgeEvent) {
            await widget.store.saveScript(event.script);
            final updated = await widget.store.loadScripts();
            await widget.bridge.syncScripts(updated);
            if (mounted) setState(() => _scripts = updated);
          } else if (event is ExecutionLogBridgeEvent) {
            await widget.store.insertLog(event.entry);
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // EventChannel may be unavailable in pure widget tests
    }
  }

  Future<void> _loadInitial() async {
    final results = await Future.wait<dynamic>([
      widget.store.loadScripts(),
      widget.bridge.checkPermissions(),
      widget.bridge.getServiceState(),
    ]);
    final scripts = results[0] as List<ClickScript>;
    await widget.bridge.syncScripts(scripts);
    if (!mounted) return;
    setState(() {
      _scripts = scripts;
      _permissions = results[1] as PermissionStatus;
      _serviceState = results[2] as ServiceState;
      _loading = false;
    });
  }

  Future<void> _refreshStatus() async {
    final perms = await widget.bridge.checkPermissions();
    final state = await widget.bridge.getServiceState();
    if (!mounted) return;
    setState(() {
      _permissions = perms;
      _serviceState = state;
    });
  }

  Future<void> _saveAndSync(ClickScript script) async {
    await widget.store.saveScript(script);
    final updated = await widget.store.loadScripts();
    await widget.bridge.syncScripts(updated);
    if (mounted) setState(() => _scripts = updated);
  }

  Future<void> _launchQuickMode(ScriptMode mode) async {
    final s = AppStringsScope.of(context);
    final now = DateTime.now().millisecondsSinceEpoch;
    final script = ClickScript(
      id: _uuid.v4(),
      name: mode == ScriptMode.single ? s.singleTarget : s.multiTarget,
      mode: mode,
      steps: [
        ClickStep(
          id: _uuid.v4(),
          type: StepType.tap,
          x: 540,
          y: 960,
          delayAfterMs: widget.settings.defaultDelayMs,
          durationMs: widget.settings.defaultTapDurationMs,
          randomRadiusPx: widget.settings.defaultRandomRadiusPx,
        ),
      ],
      markerSizeDp: widget.settings.markerSizeDp,
      markerOpacity: widget.settings.markerOpacity,
      updatedAtMs: now,
    );
    await _saveAndSync(script);
    await _launchScript(script);
  }

  Future<void> _launchScript(ClickScript script) async {
    final s = AppStringsScope.of(context);
    final perms = await widget.bridge.checkPermissions();
    if (!mounted) return;
    setState(() => _permissions = perms);

    if (!perms.isCoreReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.enableAccessibilityFirst)),
      );
      widget.onOpenPermissions();
      return;
    }

    if (script.requiresVision && !perms.screenCaptureActive) {
      await widget.bridge.requestScreenCapture();
    }

    try {
      final prepared = script.copyWith(
        markerSizeDp: widget.settings.markerSizeDp,
        markerOpacity: widget.settings.markerOpacity,
      );
      await widget.bridge.showOverlay(prepared);
      await _refreshStatus();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.overlayLaunchedFor(script.name))),
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? s.couldNotLaunchOverlay)),
      );
    }
  }

  Future<void> _openEditor([ClickScript? existing]) async {
    final s = AppStringsScope.of(context);
    final now = DateTime.now().millisecondsSinceEpoch;
    final draft = existing ??
        ClickScript(
          id: _uuid.v4(),
          name: '${s.newScript} ${_scripts.length + 1}',
          mode: ScriptMode.multi,
          folder: _selectedFolder,
          steps: [
            ClickStep(
              id: _uuid.v4(),
              type: StepType.tap,
              x: 540,
              y: 960,
              delayAfterMs: widget.settings.defaultDelayMs,
              durationMs: widget.settings.defaultTapDurationMs,
              randomRadiusPx: widget.settings.defaultRandomRadiusPx,
            ),
          ],
          markerSizeDp: widget.settings.markerSizeDp,
          markerOpacity: widget.settings.markerOpacity,
          updatedAtMs: now,
        );

    final saved = await Navigator.of(context).push<ClickScript>(
      MaterialPageRoute(
        builder: (_) => ScriptEditorScreen(
          initialScript: draft,
          settings: widget.settings,
        ),
      ),
    );
    if (saved != null) {
      await _saveAndSync(saved);
    }
  }

  Future<void> _duplicateScript(ClickScript script) async {
    final s = AppStringsScope.of(context);
    final copy = script.copyWith(
      id: _uuid.v4(),
      name: '${script.name} ${s.copySuffix}',
      steps: script.steps.map((st) => st.copyWith(id: _uuid.v4())).toList(),
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveAndSync(copy);
  }

  Future<void> _deleteScript(ClickScript script) async {
    await widget.store.deleteScript(script.id);
    final updated = await widget.store.loadScripts();
    await widget.bridge.syncScripts(updated);
    if (mounted) setState(() => _scripts = updated);
  }

  Future<void> _exportJson(ClickScript script) async {
    final s = AppStringsScope.of(context);
    await Clipboard.setData(ClipboardData(text: script.toPrettyJsonString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.jsonCopied)),
    );
  }

  Future<void> _pinShortcut(ClickScript script) async {
    final s = AppStringsScope.of(context);
    await widget.bridge.syncScripts(_scripts);
    final ok = await widget.bridge.pinScriptShortcut(script);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? s.shortcutPinned : s.shortcutUnsupported)),
    );
  }

  Future<void> _openImportDialog() async {
    final s = AppStringsScope.of(context);
    final ctrl = TextEditingController();
    try {
      final raw = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(s.importJson),
          content: TextField(
            controller: ctrl,
            maxLines: 8,
            decoration: InputDecoration(hintText: s.importJsonHint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text),
              child: Text(s.importAction),
            ),
          ],
        ),
      );
      if (raw == null || raw.trim().isEmpty) return;

      try {
        final parsed = ClickScript.fromJsonString(raw.trim());
        final imported = parsed.copyWith(
          id: _uuid.v4(),
          steps: parsed.steps.isEmpty
              ? [ClickStep(id: _uuid.v4())]
              : parsed.steps.map((st) => st.copyWith(id: _uuid.v4())).toList(),
          updatedAtMs: DateTime.now().millisecondsSinceEpoch,
        );
        await _saveAndSync(imported);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.scriptImported)),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.invalidJson)),
        );
      }
    } finally {
      ctrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    final ready =
        _permissions.isCoreReady || _serviceState.accessibilityConnected;

    final folders = _scripts
        .map((sc) => sc.folder)
        .where((f) => f.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    final visibleScripts = _selectedFolder.isEmpty
        ? _scripts
        : _scripts.where((sc) => sc.folder == _selectedFolder).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const _BrandLogo(),
            const SizedBox(width: 10),
            Text(s.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.importJson,
            icon: const Icon(Icons.file_download_outlined),
            onPressed: _openImportDialog,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'home_new_script_fab',
        onPressed: () => _openEditor(),
        backgroundColor: AppColors.primaryDeep,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(s.newScript),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadInitial,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  _HeroStatusCard(
                    ready: ready,
                    serviceState: _serviceState,
                    onSetup: widget.onOpenPermissions,
                    onHideOverlay: () async {
                      await widget.bridge.hideOverlay();
                      await _refreshStatus();
                    },
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel(s.quickLaunch),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickModeCard(
                          icon: Icons.touch_app_rounded,
                          title: s.singleTarget,
                          subtitle: s.singleTargetSub,
                          gradientColors: const [
                            Color(0xFF1D4ED8),
                            Color(0xFF0EA5E9),
                          ],
                          onTap: () => _launchQuickMode(ScriptMode.single),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickModeCard(
                          icon: Icons.gesture_rounded,
                          title: s.multiTarget,
                          subtitle: s.multiTargetSub,
                          gradientColors: const [
                            Color(0xFF6D28D9),
                            Color(0xFFA855F7),
                          ],
                          onTap: () => _launchQuickMode(ScriptMode.multi),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(s.savedScriptsTitle(visibleScripts.length)),
                  if (folders.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(s.allFolders),
                              selected: _selectedFolder.isEmpty,
                              onSelected: (_) =>
                                  setState(() => _selectedFolder = ''),
                            ),
                          ),
                          for (final folder in folders)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(folder),
                                selected: _selectedFolder == folder,
                                onSelected: (_) =>
                                    setState(() => _selectedFolder = folder),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  if (visibleScripts.isEmpty)
                    _EmptyScriptsCard(onCreate: () => _openEditor())
                  else
                    ...visibleScripts.map((sc) => _buildScriptCard(sc, s)),
                ],
              ),
            ),
    );
  }

  Widget _buildScriptCard(ClickScript script, AppStrings s) {
    final tapCount = script.steps.where((st) => st.type == StepType.tap).length;
    final swipeCount = script.steps
        .where((st) => st.type == StepType.swipe || st.type == StepType.pinch)
        .length;
    final visionCount = script.steps.where((st) => st.requiresVision).length;
    final isSingle = script.mode == ScriptMode.single;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openEditor(script),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isSingle
                          ? const [AppColors.primaryDeep, AppColors.primary]
                          : const [AppColors.accentDeep, AppColors.accent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: IconButton(
                    tooltip: s.launchOverlayTooltip,
                    icon: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                    onPressed: () => _launchScript(script),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              script.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _MiniChip(
                            label: isSingle ? s.singleBadge : s.multiBadge,
                            color: isSingle
                                ? AppColors.primary
                                : AppColors.accent,
                          ),
                          if (script.folder.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            _MiniChip(
                              label: script.folder,
                              color: AppColors.success,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (tapCount > 0)
                            _StatLabel(
                              Icons.touch_app_outlined,
                              '$tapCount ${s.tapUnit}',
                            ),
                          if (swipeCount > 0)
                            _StatLabel(
                              Icons.swipe_outlined,
                              '$swipeCount ${s.swipeUnit}',
                            ),
                          if (visionCount > 0)
                            _StatLabel(
                              Icons.center_focus_strong_outlined,
                              '$visionCount ${s.visionUnit}',
                            ),
                          _StatLabel(
                            Icons.loop_rounded,
                            _stopLabel(script.stopCondition, s),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onSelected: (action) {
                    switch (action) {
                      case 'edit':
                        _openEditor(script);
                        break;
                      case 'duplicate':
                        _duplicateScript(script);
                        break;
                      case 'export':
                        _exportJson(script);
                        break;
                      case 'pin':
                        _pinShortcut(script);
                        break;
                      case 'delete':
                        _deleteScript(script);
                        break;
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(s.edit)),
                    PopupMenuItem(value: 'duplicate', child: Text(s.duplicate)),
                    PopupMenuItem(value: 'export', child: Text(s.exportJson)),
                    PopupMenuItem(value: 'pin', child: Text(s.pinShortcut)),
                    PopupMenuItem(value: 'delete', child: Text(s.delete)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _stopLabel(StopCondition condition, AppStrings s) {
    switch (condition.mode) {
      case StopMode.infinite:
        return s.infinite;
      case StopMode.cycles:
        return s.cyclesUnit(condition.maxCycles);
      case StopMode.durationMs:
        return '${(condition.maxDurationMs / 1000).round()}s';
    }
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        'assets/images/app_icon.png',
        width: 34,
        height: 34,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primaryDeep, AppColors.primary],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _HeroStatusCard extends StatelessWidget {
  const _HeroStatusCard({
    required this.ready,
    required this.serviceState,
    required this.onSetup,
    required this.onHideOverlay,
  });

  final bool ready;
  final ServiceState serviceState;
  final VoidCallback onSetup;
  final VoidCallback onHideOverlay;

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    final dotColor = !ready
        ? AppColors.warning
        : serviceState.isRunning
            ? AppColors.primary
            : AppColors.success;

    final title = !ready
        ? s.accessibilityNeeded
        : serviceState.isRunning
            ? s.runningCycles(serviceState.completedCycles)
            : serviceState.overlayVisible
                ? s.overlayActive
                : s.engineReady;

    final subtitle = !ready
        ? s.accessibilityNeededSub
        : serviceState.overlayVisible
            ? s.overlayActiveSub
            : s.engineReadySub;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: dotColor.withValues(alpha: 0.35)),
        gradient: LinearGradient(
          colors: [
            dotColor.withValues(alpha: 0.16),
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: dotColor.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: dotColor.withValues(alpha: 0.7),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (!ready) ...[
            const SizedBox(width: 10),
            FilledButton(
              onPressed: onSetup,
              child: Text(s.setup),
            ),
          ] else if (serviceState.overlayVisible) ...[
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed: onHideOverlay,
              child: Text(s.hide),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickModeCard extends StatelessWidget {
  const _QuickModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            gradientColors.first.withValues(alpha: 0.25),
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: gradientColors.last.withValues(alpha: 0.3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradientColors),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyScriptsCard extends StatelessWidget {
  const _EmptyScriptsCard({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.playlist_add_rounded,
                size: 28,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              s.noScriptsTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              s.noScriptsSub,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: Text(s.createScript),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _StatLabel extends StatelessWidget {
  const _StatLabel(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
