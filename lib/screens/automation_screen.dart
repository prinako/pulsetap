// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../data/script_repository.dart';
import '../l10n/app_strings.dart';
import '../models/click_script.dart';
import '../services/pulsetap_bridge.dart';
import '../theme/app_theme.dart';

class AutomationScreen extends StatefulWidget {
  const AutomationScreen({
    super.key,
    required this.store,
    required this.bridge,
  });

  final ScriptStore store;
  final PulseTapBridge bridge;

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen> {
  final _uuid = const Uuid();
  int _section = 0; // 0 = notifications, 1 = schedules
  List<ClickScript> _scripts = const [];
  List<NotificationRule> _rules = const [];
  List<ScheduledTask> _schedules = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait<dynamic>([
      widget.store.loadScripts(),
      widget.store.loadNotificationRules(),
      widget.store.loadSchedules(),
    ]);
    if (!mounted) return;
    setState(() {
      _scripts = results[0] as List<ClickScript>;
      _rules = results[1] as List<NotificationRule>;
      _schedules = results[2] as List<ScheduledTask>;
      _loading = false;
    });
  }

  Future<void> _syncAllNative() async {
    await Future.wait([
      widget.bridge.syncScripts(_scripts),
      widget.bridge.syncNotificationRules(_rules),
      widget.bridge.syncSchedules(_schedules),
    ]);
  }

  Future<void> _openRuleDialog([NotificationRule? existing]) async {
    final s = AppStringsScope.of(context);
    final scripts = await widget.store.loadScripts();
    if (!mounted) return;
    if (scripts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.createScriptFirst)),
      );
      return;
    }

    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final pkgCtrl = TextEditingController(text: existing?.packageFilter ?? '');
    final titleCtrl = TextEditingController(text: existing?.titleContains ?? '');
    final textCtrl = TextEditingController(text: existing?.textContains ?? '');
    final cooldownCtrl = TextEditingController(
      text: (existing?.cooldownMs ?? 5000).toString(),
    );
    var selectedScriptId = existing?.scriptId ?? scripts.first.id;
    if (!scripts.any((sc) => sc.id == selectedScriptId)) {
      selectedScriptId = scripts.first.id;
    }

    try {
      final result = await showModalBottomSheet<NotificationRule>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setSheetState) {
              final bottom = MediaQuery.of(ctx).viewInsets.bottom;
              return Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.newRule,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: nameCtrl,
                        decoration: InputDecoration(labelText: s.ruleName),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedScriptId,
                        decoration: InputDecoration(labelText: s.targetScript),
                        items: scripts
                            .map(
                              (sc) => DropdownMenuItem(
                                value: sc.id,
                                child: Text(sc.name),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setSheetState(() => selectedScriptId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: pkgCtrl,
                        decoration: InputDecoration(labelText: s.packageFilter),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: titleCtrl,
                        decoration: InputDecoration(labelText: s.titleContains),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: textCtrl,
                        decoration: InputDecoration(labelText: s.textContains),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: cooldownCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: s.cooldownMs),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            Navigator.pop(
                              ctx,
                              NotificationRule(
                                id: existing?.id ?? _uuid.v4(),
                                name: nameCtrl.text.trim().isEmpty
                                    ? s.newRule
                                    : nameCtrl.text.trim(),
                                enabled: existing?.enabled ?? true,
                                packageFilter: pkgCtrl.text.trim(),
                                titleContains: titleCtrl.text.trim(),
                                textContains: textCtrl.text.trim(),
                                scriptId: selectedScriptId,
                                cooldownMs:
                                    (int.tryParse(cooldownCtrl.text) ?? 5000)
                                        .clamp(500, 3600000),
                              ),
                            );
                          },
                          child: Text(s.save),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );

      if (result != null) {
        await widget.store.saveNotificationRule(result);
        await _load();
        await _syncAllNative();
      }
    } finally {
      nameCtrl.dispose();
      pkgCtrl.dispose();
      titleCtrl.dispose();
      textCtrl.dispose();
      cooldownCtrl.dispose();
    }
  }

  Future<void> _openScheduleDialog([ScheduledTask? existing]) async {
    final s = AppStringsScope.of(context);
    final scripts = await widget.store.loadScripts();
    if (!mounted) return;
    if (scripts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.createScriptFirst)),
      );
      return;
    }

    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var selectedScriptId = existing?.scriptId ?? scripts.first.id;
    if (!scripts.any((sc) => sc.id == selectedScriptId)) {
      selectedScriptId = scripts.first.id;
    }
    var hour = existing?.hour ?? 9;
    var minute = existing?.minute ?? 0;
    var daysMask = existing?.daysMask ?? 0;
    var autoStart = existing?.autoStart ?? true;

    const dayLabels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    try {
      final result = await showModalBottomSheet<ScheduledTask>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setSheetState) {
              final bottom = MediaQuery.of(ctx).viewInsets.bottom;
              final formatted =
                  '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
              return Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.newSchedule,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: nameCtrl,
                        decoration: InputDecoration(labelText: s.scheduleName),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedScriptId,
                        decoration: InputDecoration(labelText: s.targetScript),
                        items: scripts
                            .map(
                              (sc) => DropdownMenuItem(
                                value: sc.id,
                                child: Text(sc.name),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setSheetState(() => selectedScriptId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.timeLabel),
                        trailing: OutlinedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: TimeOfDay(
                                hour: hour,
                                minute: minute,
                              ),
                            );
                            if (picked != null) {
                              setSheetState(() {
                                hour = picked.hour;
                                minute = picked.minute;
                              });
                            }
                          },
                          child: Text(formatted),
                        ),
                      ),
                      Text(
                        s.repeatDays,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: List.generate(7, (i) {
                          final bit = 1 << i;
                          final selected = (daysMask & bit) != 0;
                          return FilterChip(
                            label: Text(dayLabels[i]),
                            selected: selected,
                            onSelected: (on) {
                              setSheetState(() {
                                daysMask = on
                                    ? (daysMask | bit)
                                    : (daysMask & ~bit);
                              });
                            },
                          );
                        }),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.autoStartRun),
                        value: autoStart,
                        onChanged: (v) => setSheetState(() => autoStart = v),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            Navigator.pop(
                              ctx,
                              ScheduledTask(
                                id: existing?.id ?? _uuid.v4(),
                                name: nameCtrl.text.trim().isEmpty
                                    ? '${s.newSchedule} $formatted'
                                    : nameCtrl.text.trim(),
                                enabled: existing?.enabled ?? true,
                                scriptId: selectedScriptId,
                                hour: hour,
                                minute: minute,
                                daysMask: daysMask,
                                autoStart: autoStart,
                              ),
                            );
                          },
                          child: Text(s.save),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );

      if (result != null) {
        await widget.store.saveSchedule(result);
        await _load();
        await _syncAllNative();
      }
    } finally {
      nameCtrl.dispose();
    }
  }

  String _scriptName(String id) {
    final found = _scripts.where((s) => s.id == id);
    return found.isEmpty ? id : found.first.name;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.automationTitle),
        actions: [
          IconButton(
            tooltip: s.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'automation_new_trigger_fab',
        onPressed: () =>
            _section == 0 ? _openRuleDialog() : _openScheduleDialog(),
        backgroundColor: AppColors.accentDeep,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(_section == 0 ? s.newRule : s.newSchedule),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment(
                    value: 0,
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: Text(s.notifTriggersTab),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: const Icon(Icons.alarm_rounded),
                    label: Text(s.schedulesTab),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (sel) =>
                    setState(() => _section = sel.first),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _section == 0
                    ? _buildRulesList(s)
                    : _buildSchedulesList(s),
          ),
        ],
      ),
    );
  }

  Widget _buildRulesList(AppStrings s) {
    if (_rules.isEmpty) {
      return Center(
        child: Text(
          s.noRulesYet,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      itemCount: _rules.length,
      itemBuilder: (context, index) {
        final rule = _rules[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              title: Text(rule.name),
              subtitle: Text(
                '${_scriptName(rule.scriptId)}'
                '${rule.packageFilter.isNotEmpty ? ' • ${rule.packageFilter}' : ''}'
                '${rule.titleContains.isNotEmpty ? ' • "${rule.titleContains}"' : ''}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: rule.enabled,
                    onChanged: (v) async {
                      await widget.store
                          .saveNotificationRule(rule.copyWith(enabled: v));
                      await _load();
                      await _syncAllNative();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      await widget.store.deleteNotificationRule(rule.id);
                      await _load();
                      await _syncAllNative();
                    },
                  ),
                ],
              ),
              onTap: () => _openRuleDialog(rule),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSchedulesList(AppStrings s) {
    if (_schedules.isEmpty) {
      return Center(
        child: Text(
          s.noSchedulesYet,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      itemCount: _schedules.length,
      itemBuilder: (context, index) {
        final sched = _schedules[index];
        final repeatLabel = sched.daysMask == 0
            ? s.oneShot
            : (sched.daysMask == 127 ? s.everyDay : 'Mask ${sched.daysMask}');
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                child: Text(
                  sched.formattedTime,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              title: Text(sched.name),
              subtitle: Text('${_scriptName(sched.scriptId)} • $repeatLabel'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: sched.enabled,
                    onChanged: (v) async {
                      await widget.store
                          .saveSchedule(sched.copyWith(enabled: v));
                      await _load();
                      await _syncAllNative();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      await widget.store.deleteSchedule(sched.id);
                      await _load();
                      await _syncAllNative();
                    },
                  ),
                ],
              ),
              onTap: () => _openScheduleDialog(sched),
            ),
          ),
        );
      },
    );
  }
}
