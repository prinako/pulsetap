// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/script_repository.dart';
import '../l10n/app_strings.dart';
import '../models/click_script.dart';
import '../theme/app_theme.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key, required this.store});

  final ScriptStore store;

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  List<ExecutionLogEntry> _logs = const [];
  String _filter = 'all';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await widget.store.loadLogs();
    if (!mounted) return;
    setState(() {
      _logs = rows;
      _loading = false;
    });
  }

  Future<void> _clear() async {
    await widget.store.clearLogs();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    final filtered = _filter == 'all'
        ? _logs
        : _logs.where((e) => e.level == _filter).toList();

    final filterLabels = {
      'all': s.filterAll,
      'info': s.filterInfo,
      'warn': s.filterWarn,
      'error': s.filterError,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(s.executionLogs),
        actions: [
          IconButton(
            tooltip: s.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
          if (_logs.isNotEmpty)
            IconButton(
              tooltip: s.clearLogs,
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _clear,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                for (final lvl in ['all', 'info', 'warn', 'error'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filterLabels[lvl]!),
                      selected: _filter == lvl,
                      onSelected: (_) => setState(() => _filter = lvl),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 44,
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              s.noLogsYet,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final entry = filtered[index];
                            final ts = DateTime.fromMillisecondsSinceEpoch(
                              entry.timestampMs,
                            );
                            final timeStr =
                                '${ts.hour.toString().padLeft(2, '0')}:'
                                '${ts.minute.toString().padLeft(2, '0')}:'
                                '${ts.second.toString().padLeft(2, '0')}';
                            final color = switch (entry.level) {
                              'error' => AppColors.danger,
                              'warn' => AppColors.warning,
                              _ => AppColors.primary,
                            };

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(top: 4),
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              entry.message,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              entry.scriptName.isEmpty
                                                  ? timeStr
                                                  : '$timeStr • ${entry.scriptName}',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.textSecondary,
                                                fontFeatures: [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
