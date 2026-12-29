// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/script_repository.dart';
import '../l10n/app_strings.dart';
import '../models/click_script.dart';
import '../theme/app_theme.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.initialSettings,
    required this.store,
    required this.onSettingsChanged,
  });

  final AppSettings initialSettings;
  final ScriptStore store;
  final ValueChanged<AppSettings> onSettingsChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSettings != widget.initialSettings) {
      _settings = widget.initialSettings;
    }
  }

  void _preview(AppSettings next) {
    setState(() => _settings = next);
  }

  Future<void> _commit(AppSettings next) async {
    setState(() => _settings = next);
    widget.onSettingsChanged(next);
    await widget.store.saveSettings(next);
  }

  Future<void> _resetDefaults() async {
    final s = AppStringsScope.of(context);
    final defaults = AppSettings(localeCode: _settings.localeCode);
    await _commit(defaults);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.restoredDefaults)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.settingsTitle),
        actions: [
          TextButton(
            onPressed: _resetDefaults,
            child: Text(s.reset),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _GroupTitle(s.languageGroup),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'system',
                      label: Text(s.languageSystem),
                    ),
                    ButtonSegment(
                      value: 'en_US',
                      label: Text(s.languageEnUs),
                    ),
                    ButtonSegment(
                      value: 'pt_BR',
                      label: Text(s.languagePtBr),
                    ),
                  ],
                  selected: {_settings.localeCode},
                  onSelectionChanged: (sel) {
                    _commit(_settings.copyWith(localeCode: sel.first));
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _GroupTitle(s.overlayMarkerPreview),
          const SizedBox(height: 10),
          Card(
            child: Container(
              height: 112,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [AppColors.surfaceElevated, AppColors.surface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LiveMarkerPreview(
                    label: '1',
                    sizeDp: _settings.markerSizeDp.toDouble(),
                    opacity: _settings.markerOpacity,
                    color: AppColors.primaryDeep,
                  ),
                  const SizedBox(width: 28),
                  _LiveMarkerPreview(
                    label: '2',
                    sizeDp: _settings.markerSizeDp.toDouble(),
                    opacity: _settings.markerOpacity,
                    color: AppColors.accentDeep,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _GroupTitle(s.overlayAppearance),
          const SizedBox(height: 10),
          _SliderCard(
            icon: Icons.circle_outlined,
            label: s.targetMarkerSize,
            valueLabel: '${_settings.markerSizeDp} dp',
            value: _settings.markerSizeDp.toDouble(),
            min: 28,
            max: 68,
            divisions: 20,
            onChanged: (v) =>
                _preview(_settings.copyWith(markerSizeDp: v.round())),
            onChangeEnd: (v) =>
                _commit(_settings.copyWith(markerSizeDp: v.round())),
          ),
          _SliderCard(
            icon: Icons.opacity_rounded,
            label: s.targetMarkerOpacity,
            valueLabel: '${(_settings.markerOpacity * 100).round()}%',
            value: _settings.markerOpacity,
            min: 0.3,
            max: 1.0,
            divisions: 14,
            onChanged: (v) => _preview(_settings.copyWith(markerOpacity: v)),
            onChangeEnd: (v) => _commit(_settings.copyWith(markerOpacity: v)),
          ),
          const SizedBox(height: 20),
          _GroupTitle(s.defaultGestureTiming),
          const SizedBox(height: 10),
          _SliderCard(
            icon: Icons.schedule_rounded,
            label: s.clickInterval,
            valueLabel: '${_settings.defaultDelayMs} ms',
            value: _settings.defaultDelayMs.toDouble(),
            min: 50,
            max: 2000,
            divisions: 39,
            onChanged: (v) =>
                _preview(_settings.copyWith(defaultDelayMs: v.round())),
            onChangeEnd: (v) =>
                _commit(_settings.copyWith(defaultDelayMs: v.round())),
          ),
          _SliderCard(
            icon: Icons.touch_app_outlined,
            label: s.tapHoldDuration,
            valueLabel: '${_settings.defaultTapDurationMs} ms',
            value: _settings.defaultTapDurationMs.toDouble(),
            min: 10,
            max: 500,
            divisions: 49,
            onChanged: (v) =>
                _preview(_settings.copyWith(defaultTapDurationMs: v.round())),
            onChangeEnd: (v) =>
                _commit(_settings.copyWith(defaultTapDurationMs: v.round())),
          ),
          _SliderCard(
            icon: Icons.swipe_outlined,
            label: s.swipeDuration,
            valueLabel: '${_settings.defaultSwipeDurationMs} ms',
            value: _settings.defaultSwipeDurationMs.toDouble(),
            min: 100,
            max: 1500,
            divisions: 28,
            onChanged: (v) =>
                _preview(_settings.copyWith(defaultSwipeDurationMs: v.round())),
            onChangeEnd: (v) =>
                _commit(_settings.copyWith(defaultSwipeDurationMs: v.round())),
          ),
          _SliderCard(
            icon: Icons.grain_rounded,
            label: s.antiDetectionOffset,
            valueLabel: '±${_settings.defaultRandomRadiusPx.round()} px',
            value: _settings.defaultRandomRadiusPx,
            min: 0,
            max: 40,
            divisions: 40,
            onChanged: (v) =>
                _preview(_settings.copyWith(defaultRandomRadiusPx: v)),
            onChangeEnd: (v) =>
                _commit(_settings.copyWith(defaultRandomRadiusPx: v)),
          ),
          const SizedBox(height: 20),
          _GroupTitle(s.aboutGroup),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(
                Icons.privacy_tip_outlined,
                color: AppColors.primary,
              ),
              title: Text(s.privacyPolicy),
              subtitle: Text(
                s.privacyPolicySub,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveMarkerPreview extends StatelessWidget {
  const _LiveMarkerPreview({
    required this.label,
    required this.sizeDp,
    required this.opacity,
    required this.color,
  });

  final String label;
  final double sizeDp;
  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: sizeDp,
        height: sizeDp,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.85),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.45),
              blurRadius: 12,
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);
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

class _SliderCard extends StatelessWidget {
  const _SliderCard({
    required this.icon,
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final IconData icon;
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      valueLabel,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged,
                onChangeEnd: onChangeEnd,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
