import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import '../widgets/responsive_layout.dart';

/// Dedicated Guardian Profile & Smart Crib Settings screen.
/// Pushed via Navigator so iOS 26+ renders a native Liquid Glass Back button.
class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  bool _pushAlerts = true;
  bool _lowLatencyWifi = true;
  bool _nightVisionAuto = true;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AdaptiveScaffold(
      backgroundColor: colorScheme.surface,
      useHeroBackButton: true,
      appBar: AdaptiveAppBar(
        title: 'Guardian Profile',
        useNativeToolbar: true,
        tintColor: colorScheme.primary,
        actions: [
          AdaptiveAppBarAction(
            iosSymbol: 'checkmark.circle',
            icon: Icons.check_circle_outline_rounded,
            label: 'Done',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      body: ResponsiveScrollBody(
        includeBottomTabClearance: false,
        children: [
          const _GuardianIdentityCard(),
          const SizedBox(height: 16),
          _SettingsToggleCard(
            pushAlerts: _pushAlerts,
            lowLatencyWifi: _lowLatencyWifi,
            nightVisionAuto: _nightVisionAuto,
            onPushChanged: (v) => setState(() => _pushAlerts = v),
            onWifiChanged: (v) => setState(() => _lowLatencyWifi = v),
            onNightVisionChanged: (v) => setState(() => _nightVisionAuto = v),
          ),
          const SizedBox(height: 16),
          _FamilyLinksCard(
            onActionTap: (msg) => AdaptiveSnackBar.show(
              context,
              message: msg,
              type: AdaptiveSnackBarType.info,
            ),
          ),
        ],
      ),
    );
  }
}

class _GuardianIdentityCard extends StatelessWidget {
  const _GuardianIdentityCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: colorScheme.primaryFixed,
            child: Icon(
              Icons.person_rounded,
              size: 32,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sarah Jenkins',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Leo\'s Mother • Admin Guardian',
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsToggleCard extends StatelessWidget {
  const _SettingsToggleCard({
    required this.pushAlerts,
    required this.lowLatencyWifi,
    required this.nightVisionAuto,
    required this.onPushChanged,
    required this.onWifiChanged,
    required this.onNightVisionChanged,
  });

  final bool pushAlerts;
  final bool lowLatencyWifi;
  final bool nightVisionAuto;
  final ValueChanged<bool> onPushChanged;
  final ValueChanged<bool> onWifiChanged;
  final ValueChanged<bool> onNightVisionChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          _SettingSwitchRow(
            icon: Icons.notifications_outlined,
            title: 'Priority Push Alerts',
            subtitle: 'Sound & rollover alerts active',
            value: pushAlerts,
            onChanged: onPushChanged,
          ),
          const Divider(height: 20),
          _SettingSwitchRow(
            icon: Icons.wifi_rounded,
            title: '5GHz Ultra Low Latency',
            subtitle: 'Smart Crib WiFi • Connected',
            value: lowLatencyWifi,
            onChanged: onWifiChanged,
          ),
          const Divider(height: 20),
          _SettingSwitchRow(
            icon: Icons.bedtime_outlined,
            title: 'Auto Infrared Night Vision',
            subtitle: 'Switches automatically in low light',
            value: nightVisionAuto,
            onChanged: onNightVisionChanged,
          ),
        ],
      ),
    );
  }
}

class _SettingSwitchRow extends StatelessWidget {
  const _SettingSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, color: colorScheme.primary, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.labelLarge,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        AdaptiveSwitch(
          value: value,
          activeColor: colorScheme.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _FamilyLinksCard extends StatelessWidget {
  const _FamilyLinksCard({required this.onActionTap});

  final ValueChanged<String> onActionTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.family_restroom, color: colorScheme.primary),
              title: const Text('Manage Family Members'),
              subtitle: const Text('2 guardians linked'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onActionTap('2 guardians linked to Baby Leo\'s crib'),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.verified_user_outlined, color: colorScheme.primary),
              title: const Text('Crib Firmware & Calibration'),
              subtitle: const Text('LullabyCare v2.4 • Up to date'),
              trailing: Icon(Icons.check_circle, color: colorScheme.primary),
              onTap: () => onActionTap('Crib firmware is up to date'),
            ),
          ],
        ),
      ),
    );
  }
}
