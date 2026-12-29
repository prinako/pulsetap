// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../l10n/app_strings.dart';
import '../models/click_script.dart';
import '../theme/app_theme.dart';

class ScriptEditorScreen extends StatefulWidget {
  const ScriptEditorScreen({
    super.key,
    required this.initialScript,
    required this.settings,
  });

  final ClickScript initialScript;
  final AppSettings settings;

  @override
  State<ScriptEditorScreen> createState() => _ScriptEditorScreenState();
}

class _ScriptEditorScreenState extends State<ScriptEditorScreen> {
  final _uuid = const Uuid();
  late final TextEditingController _nameController;
  late ScriptMode _mode;
  late StopCondition _stopCondition;
  late List<ClickStep> _steps;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialScript.name);
    _mode = widget.initialScript.mode;
    _stopCondition = widget.initialScript.stopCondition;
    _steps = List<ClickStep>.from(widget.initialScript.steps);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addStep(StepType type) {
    setState(() {
      _steps.add(
        ClickStep(
          id: _uuid.v4(),
          type: type,
          x: 540,
          y: 960,
          endX: 540,
          endY: 560,
          delayAfterMs: widget.settings.defaultDelayMs,
          durationMs: type == StepType.swipe
              ? widget.settings.defaultSwipeDurationMs
              : widget.settings.defaultTapDurationMs,
          randomRadiusPx: widget.settings.defaultRandomRadiusPx,
        ),
      );
    });
  }

  Future<void> _editStepSheet(int index) async {
    final s = AppStringsScope.of(context);
    final step = _steps[index];
    final xCtrl = TextEditingController(text: step.x.round().toString());
    final yCtrl = TextEditingController(text: step.y.round().toString());
    final endXCtrl = TextEditingController(text: step.endX.round().toString());
    final endYCtrl = TextEditingController(text: step.endY.round().toString());
    final delayCtrl = TextEditingController(text: step.delayAfterMs.toString());
    final durCtrl = TextEditingController(text: step.durationMs.toString());
    final jitterCtrl =
        TextEditingController(text: step.randomRadiusPx.round().toString());
    final repeatCtrl = TextEditingController(text: step.repeatCount.toString());
    var type = step.type;

    try {
      final updated = await showModalBottomSheet<ClickStep>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            s.configureTarget(index + 1),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SegmentedButton<StepType>(
                          segments: [
                            ButtonSegment(
                              value: StepType.tap,
                              label: Text(s.tap),
                            ),
                            ButtonSegment(
                              value: StepType.swipe,
                              label: Text(s.swipe),
                            ),
                          ],
                          selected: {type},
                          onSelectionChanged: (sel) =>
                              setSheetState(() => type = sel.first),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: xCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: s.startX),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: yCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: s.startY),
                          ),
                        ),
                      ],
                    ),
                    if (type == StepType.swipe) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: endXCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(labelText: s.endX),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: endYCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(labelText: s.endY),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: delayCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                InputDecoration(labelText: s.delayAfterMs),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: durCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                InputDecoration(labelText: s.durationMs),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: jitterCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                InputDecoration(labelText: s.randomOffsetPx),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: repeatCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: s.repeats),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.pop(
                            ctx,
                            step.copyWith(
                              type: type,
                              x: double.tryParse(xCtrl.text) ?? step.x,
                              y: double.tryParse(yCtrl.text) ?? step.y,
                              endX: double.tryParse(endXCtrl.text) ?? step.endX,
                              endY: double.tryParse(endYCtrl.text) ?? step.endY,
                              delayAfterMs: (int.tryParse(delayCtrl.text) ??
                                      step.delayAfterMs)
                                  .clamp(10, 3600000),
                              durationMs:
                                  (int.tryParse(durCtrl.text) ?? step.durationMs)
                                      .clamp(1, 60000),
                              randomRadiusPx:
                                  (double.tryParse(jitterCtrl.text) ??
                                          step.randomRadiusPx)
                                      .clamp(0, 200),
                              repeatCount: (int.tryParse(repeatCtrl.text) ??
                                      step.repeatCount)
                                  .clamp(1, 9999),
                            ),
                          );
                        },
                        child: Text(s.applyChanges),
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

      if (updated != null && mounted) {
        setState(() => _steps[index] = updated);
      }
    } finally {
      xCtrl.dispose();
      yCtrl.dispose();
      endXCtrl.dispose();
      endYCtrl.dispose();
      delayCtrl.dispose();
      durCtrl.dispose();
      jitterCtrl.dispose();
      repeatCtrl.dispose();
    }
  }

  void _saveAndClose() {
    final s = AppStringsScope.of(context);
    final name = _nameController.text.trim().isEmpty
        ? s.untitledScript
        : _nameController.text.trim();
    final result = widget.initialScript.copyWith(
      name: name,
      mode: _mode,
      steps: _steps,
      stopCondition: _stopCondition,
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.editScriptTitle),
        actions: [
          FilledButton(
            onPressed: _steps.isEmpty ? null : _saveAndClose,
            child: Text(s.save),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: s.scriptName,
                      prefixIcon: const Icon(Icons.edit_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.stopCondition,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<StopMode>(
                      segments: [
                        ButtonSegment(
                          value: StopMode.infinite,
                          label: Text(s.infinite),
                        ),
                        ButtonSegment(
                          value: StopMode.cycles,
                          label: Text(s.cycles),
                        ),
                        ButtonSegment(
                          value: StopMode.durationMs,
                          label: Text(s.timer),
                        ),
                      ],
                      selected: {_stopCondition.mode},
                      onSelectionChanged: (sel) {
                        setState(() {
                          _stopCondition =
                              _stopCondition.copyWith(mode: sel.first);
                        });
                      },
                    ),
                  ),
                  if (_stopCondition.mode == StopMode.cycles) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: _stopCondition.maxCycles.toString(),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: s.numberOfCycles,
                        prefixIcon: const Icon(Icons.repeat_rounded),
                      ),
                      onChanged: (v) {
                        final parsed = int.tryParse(v);
                        if (parsed != null && parsed > 0) {
                          _stopCondition =
                              _stopCondition.copyWith(maxCycles: parsed);
                        }
                      },
                    ),
                  ] else if (_stopCondition.mode == StopMode.durationMs) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue:
                          (_stopCondition.maxDurationMs ~/ 1000).toString(),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: s.runDurationSeconds,
                        prefixIcon: const Icon(Icons.timer_outlined),
                      ),
                      onChanged: (v) {
                        final parsed = int.tryParse(v);
                        if (parsed != null && parsed > 0) {
                          _stopCondition = _stopCondition.copyWith(
                            maxDurationMs: parsed * 1000,
                          );
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                s.targetsTitle(_steps.length),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: AppColors.textSecondary,
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _addStep(StepType.tap),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(s.tap),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _addStep(StepType.swipe),
                    icon: const Icon(Icons.swipe_outlined, size: 18),
                    label: Text(s.swipe),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _steps.length,
            onReorderItem: (oldIndex, newIndex) {
              setState(() {
                final item = _steps.removeAt(oldIndex);
                _steps.insert(newIndex, item);
              });
            },
            itemBuilder: (context, index) {
              final step = _steps[index];
              final isSwipe = step.type == StepType.swipe;
              final badgeColor =
                  isSwipe ? AppColors.accent : AppColors.primary;

              return Padding(
                key: ValueKey(step.id),
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _editStepSheet(index),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.16),
                              border: Border.all(
                                color: badgeColor.withValues(alpha: 0.45),
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: badgeColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: badgeColor.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        (isSwipe ? s.swipe : s.tap)
                                            .toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: badgeColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        isSwipe
                                            ? '(${step.x.round()}, ${step.y.round()}) → (${step.endX.round()}, ${step.endY.round()})'
                                            : '(${step.x.round()}, ${step.y.round()})',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${s.delayShort} ${step.delayAfterMs}ms • ${s.durShort} ${step.durationMs}ms • ×${step.repeatCount}'
                                  '${step.randomRadiusPx > 0 ? ' • ±${step.randomRadiusPx.round()}px' : ''}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: _steps.length <= 1
                                ? null
                                : () => setState(() => _steps.removeAt(index)),
                          ),
                          const Icon(
                            Icons.drag_indicator_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
