// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/click_script.dart';
import '../services/pulsetap_bridge.dart';
import '../theme/app_theme.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key, required this.bridge});

  final PulseTapBridge bridge;

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  PermissionStatus _status = const PermissionStatus();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final s = await widget.bridge.checkPermissions();
    if (!mounted) return;
    setState(() {
      _status = s;
      _loading = false;
    });
  }

  Future<void> _showAccessibilityDisclosure() async {
    final s = AppStringsScope.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          Icons.accessibility_new_rounded,
          color: AppColors.primary,
          size: 32,
        ),
        title: Text(s.accessibilityDisclosureTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.accessibilityDisclosureBody,
                style: const TextStyle(height: 1.4),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.accessibilityDisclosurePrivacy,
                        style: const TextStyle(fontSize: 12.5, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.decline),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.acceptAndContinue),
          ),
        ],
      ),
    );
    if (accepted == true) {
      await widget.bridge.openAccessibilitySettings();
    }
  }

  int get _grantedCount {
    var count = 0;
    if (_status.accessibility) count++;
    if (_status.overlay) count++;
    if (_status.notifications) count++;
    if (_status.batteryOptimizationIgnored) count++;
    if (_status.notificationListener) count++;
    if (_status.exactAlarm) count++;
    if (_status.screenCaptureActive) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStringsScope.of(context);
    final granted = _grantedCount;
    const total = 7;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.accessAndPermissions),
        actions: [
          IconButton(
            tooltip: s.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.setupProgress,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              s.grantedOfTotal(granted, total),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _status.isCoreReady
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: granted / total,
                            minHeight: 8,
                            backgroundColor: AppColors.surfaceElevated,
                            color: _status.isCoreReady
                                ? AppColors.success
                                : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _PermissionCard(
                  icon: Icons.accessibility_new_rounded,
                  title: s.accessibilityService,
                  badge: s.requiredBadge,
                  subtitle: s.accessibilityServiceSub,
                  granted: _status.accessibility,
                  activeLabel: s.active,
                  enableLabel: s.enable,
                  onGrant: _showAccessibilityDisclosure,
                ),
                _PermissionCard(
                  icon: Icons.layers_outlined,
                  title: s.displayOverApps,
                  badge: s.recommendedBadge,
                  subtitle: s.displayOverAppsSub,
                  granted: _status.overlay,
                  activeLabel: s.active,
                  enableLabel: s.enable,
                  onGrant: () => widget.bridge.openOverlaySettings(),
                ),
                _PermissionCard(
                  icon: Icons.center_focus_strong_outlined,
                  title: s.screenCapture,
                  badge: s.optionalBadge,
                  subtitle: s.screenCaptureSub,
                  granted: _status.screenCaptureActive,
                  activeLabel: s.stopCapture,
                  enableLabel: s.startCapture,
                  allowActionWhenGranted: true,
                  onGrant: () async {
                    if (_status.screenCaptureActive) {
                      await widget.bridge.stopScreenCapture();
                    } else {
                      await widget.bridge.requestScreenCapture();
                    }
                    await _refresh();
                  },
                ),
                _PermissionCard(
                  icon: Icons.notifications_active_outlined,
                  title: s.notificationAccess,
                  badge: s.optionalBadge,
                  subtitle: s.notificationAccessSub,
                  granted: _status.notificationListener,
                  activeLabel: s.active,
                  enableLabel: s.enable,
                  onGrant: () =>
                      widget.bridge.openNotificationListenerSettings(),
                ),
                _PermissionCard(
                  icon: Icons.alarm_rounded,
                  title: s.exactAlarms,
                  badge: s.optionalBadge,
                  subtitle: s.exactAlarmsSub,
                  granted: _status.exactAlarm,
                  activeLabel: s.active,
                  enableLabel: s.enable,
                  onGrant: () => widget.bridge.openExactAlarmSettings(),
                ),
                _PermissionCard(
                  icon: Icons.notifications_outlined,
                  title: s.notifications,
                  badge: s.optionalBadge,
                  subtitle: s.notificationsSub,
                  granted: _status.notifications,
                  activeLabel: s.active,
                  enableLabel: s.enable,
                  onGrant: () async {
                    await widget.bridge.requestNotificationPermission();
                    await _refresh();
                  },
                ),
                _PermissionCard(
                  icon: Icons.battery_charging_full_rounded,
                  title: s.ignoreBatteryOpt,
                  badge: s.recommendedBadge,
                  subtitle: s.ignoreBatteryOptSub,
                  granted: _status.batteryOptimizationIgnored,
                  activeLabel: s.active,
                  enableLabel: s.enable,
                  onGrant: () =>
                      widget.bridge.requestIgnoreBatteryOptimization(),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.sideloadTipTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.sideloadTipBody,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.granted,
    required this.activeLabel,
    required this.enableLabel,
    required this.onGrant,
    this.allowActionWhenGranted = false,
  });

  final IconData icon;
  final String title;
  final String badge;
  final String subtitle;
  final bool granted;
  final String activeLabel;
  final String enableLabel;
  final VoidCallback onGrant;
  final bool allowActionWhenGranted;

  @override
  Widget build(BuildContext context) {
    final accent = granted ? AppColors.success : AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: accent, size: 22),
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
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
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
              const SizedBox(width: 10),
              if (granted && !allowActionWhenGranted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        activeLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                )
              else
                FilledButton.tonal(
                  onPressed: onGrant,
                  child: Text(granted ? activeLabel : enableLabel),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
