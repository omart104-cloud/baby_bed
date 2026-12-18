import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import '../widgets/responsive_layout.dart';

enum AlarmLogSortOrder { newest, priority }

class _GuardEventEntry {
  const _GuardEventEntry({
    required this.title,
    required this.time,
    required this.detail,
    required this.status,
    required this.recencyRank,
    required this.priorityRank,
    required this.isHighPriority,
    required this.icon,
  });

  final String title;
  final String time;
  final String detail;
  final String status;
  final int recencyRank;
  final int priorityRank;
  final bool isHighPriority;
  final IconData icon;
}

class MotionAlarmScreen extends StatefulWidget {
  const MotionAlarmScreen({
    super.key,
    this.sortOrder = AlarmLogSortOrder.newest,
    this.onActiveShieldsChanged,
  });

  final AlarmLogSortOrder sortOrder;
  final ValueChanged<int>? onActiveShieldsChanged;

  @override
  State<MotionAlarmScreen> createState() => MotionAlarmScreenState();
}

class MotionAlarmScreenState extends State<MotionAlarmScreen> {
  bool _masterGuardActive = true;
  int _sensitivityIndex = 1; // 0: Low, 1: Medium, 2: High

  bool _alertRollover = true;
  bool _alertBoundary = true;
  bool _alertSound = true;
  bool _alertInactivity = true;

  String _selectedSound = 'chime';
  bool _emergencyBreakthrough = true;

  static const List<String> _sensitivityLabels = ['Low', 'Medium', 'High'];

  static const List<_GuardEventEntry> _baseGuardEvents = [
    _GuardEventEntry(
      title: 'Rollover Alert',
      time: '03:24 AM',
      detail: 'Leo moved from back to side. Settled naturally within 12 seconds.',
      status: 'Resolved automatically • Safe posture',
      recencyRank: 2,
      priorityRank: 1,
      isHighPriority: false,
      icon: Icons.sync,
    ),
    _GuardEventEntry(
      title: 'Sound Threshold (68 dB)',
      time: 'Yesterday 23:10',
      detail: 'Mild fussing detected after pacifier dropped.',
      status: 'Sound lasted 18s • White noise auto-resumed',
      recencyRank: 1,
      priorityRank: 2,
      isHighPriority: true,
      icon: Icons.graphic_eq,
    ),
  ];

  int get _activeShieldsCount {
    if (!_masterGuardActive) return 0;
    int count = 0;
    if (_alertRollover) count++;
    if (_alertBoundary) count++;
    if (_alertSound) count++;
    if (_alertInactivity) count++;
    return count;
  }

  void _notifyShieldsChanged() {
    widget.onActiveShieldsChanged?.call(_activeShieldsCount);
  }

  void resetDefaults() {
    setState(() {
      _masterGuardActive = true;
      _sensitivityIndex = 1;
      _alertRollover = true;
      _alertBoundary = true;
      _alertSound = true;
      _alertInactivity = true;
      _selectedSound = 'chime';
      _emergencyBreakthrough = true;
    });
    _notifyShieldsChanged();
    AdaptiveSnackBar.show(
      context,
      message: 'Motion guard restored to recommended defaults',
      type: AdaptiveSnackBarType.success,
    );
  }

  void _showBoundaryEditorDialog() {
    AdaptiveAlertDialog.show(
      context: context,
      title: 'Adjust Crib Boundary',
      icon: PlatformInfo.isIOS26OrHigher() ? 'viewfinder' : Icons.crop_free,
      iconColor: Theme.of(context).colorScheme.primary,
      message:
          'Drag the 4 corner anchors on the overhead crib feed to recalibrate Leo\'s mattress perimeter. Anything outside this boundary will be filtered out.',
      actions: [
        AlertAction(
          title: 'Cancel',
          style: AlertActionStyle.cancel,
          onPressed: () {},
        ),
        AlertAction(
          title: 'Save Boundary',
          style: AlertActionStyle.primary,
          onPressed: () {
            AdaptiveSnackBar.show(
              context,
              message: 'Mattress boundary recalibrated & saved.',
              type: AdaptiveSnackBarType.success,
            );
          },
        ),
      ],
    );
  }

  List<_GuardEventEntry> get _sortedEvents {
    final copy = List<_GuardEventEntry>.of(_baseGuardEvents);
    if (widget.sortOrder == AlarmLogSortOrder.newest) {
      copy.sort((a, b) => b.recencyRank.compareTo(a.recencyRank));
    } else {
      copy.sort((a, b) => b.priorityRank.compareTo(a.priorityRank));
    }
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScrollBody(
      children: [
        _MasterAlarmCard(
          masterGuardActive: _masterGuardActive,
          onMasterChanged: (v) {
            setState(() => _masterGuardActive = v);
            _notifyShieldsChanged();
          },
        ),
        const SizedBox(height: 16),
        _SensitivityCard(
          labels: _sensitivityLabels,
          selectedIndex: _sensitivityIndex,
          onChanged: (i) => setState(() => _sensitivityIndex = i),
        ),
        const SizedBox(height: 16),
        _SmartShieldsCard(
          masterActive: _masterGuardActive,
          activeCount: _activeShieldsCount,
          rollover: _alertRollover,
          boundary: _alertBoundary,
          sound: _alertSound,
          inactivity: _alertInactivity,
          onRolloverChanged: (v) {
            setState(() => _alertRollover = v);
            _notifyShieldsChanged();
          },
          onBoundaryChanged: (v) {
            setState(() => _alertBoundary = v);
            _notifyShieldsChanged();
          },
          onSoundChanged: (v) {
            setState(() => _alertSound = v);
            _notifyShieldsChanged();
          },
          onInactivityChanged: (v) {
            setState(() => _alertInactivity = v);
            _notifyShieldsChanged();
          },
        ),
        const SizedBox(height: 16),
        _DetectionZoneCard(onEditBoundary: _showBoundaryEditorDialog),
        const SizedBox(height: 16),
        _SoundSettingsCard(
          selectedSound: _selectedSound,
          emergencyBreakthrough: _emergencyBreakthrough,
          onSoundSelected: (s) => setState(() => _selectedSound = s),
          onBreakthroughChanged: (v) =>
              setState(() => _emergencyBreakthrough = v),
        ),
        const SizedBox(height: 16),
        _RecentGuardEventsCard(
          events: _sortedEvents,
          sortOrder: widget.sortOrder,
        ),
      ],
    );
  }
}

class _MasterAlarmCard extends StatelessWidget {
  const _MasterAlarmCard({
    required this.masterGuardActive,
    required this.onMasterChanged,
  });

  final bool masterGuardActive;
  final ValueChanged<bool> onMasterChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colorScheme.primaryFixed.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  masterGuardActive
                      ? Icons.verified_user_rounded
                      : Icons.shield_outlined,
                  color: colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CRIB SECURITY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      masterGuardActive
                          ? 'Motion Guard: ACTIVE'
                          : 'Motion Guard: PAUSED',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AdaptiveSwitch(
                value: masterGuardActive,
                activeColor: colorScheme.primary,
                onChanged: onMasterChanged,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colorScheme.primaryFixed.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.spa, color: colorScheme.primary, size: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Guarding crib boundaries & posture gently',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onPrimaryFixed,
                    ),
                    overflow: TextOverflow.ellipsis,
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

class _SensitivityCard extends StatelessWidget {
  const _SensitivityCard({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final current = labels[selectedIndex];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.tune, color: colorScheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Detection Sensitivity',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryFixed.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  current == 'Medium' ? 'Medium (Recommended)' : current,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryFixed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Ignores tiny chest rises from breathing, triggers only on posture shifts, restless turning, and rollover.',
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          AdaptiveSegmentedControl(
            labels: labels,
            selectedIndex: selectedIndex,
            color: colorScheme.primary,
            onValueChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SmartShieldsCard extends StatelessWidget {
  const _SmartShieldsCard({
    required this.masterActive,
    required this.activeCount,
    required this.rollover,
    required this.boundary,
    required this.sound,
    required this.inactivity,
    required this.onRolloverChanged,
    required this.onBoundaryChanged,
    required this.onSoundChanged,
    required this.onInactivityChanged,
  });

  final bool masterActive;
  final int activeCount;
  final bool rollover;
  final bool boundary;
  final bool sound;
  final bool inactivity;
  final ValueChanged<bool> onRolloverChanged;
  final ValueChanged<bool> onBoundaryChanged;
  final ValueChanged<bool> onSoundChanged;
  final ValueChanged<bool> onInactivityChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.radar, color: colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Smart Detection Shields',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$activeCount Active',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ShieldToggleRow(
            icon: Icons.screen_rotation_alt,
            iconBg: colorScheme.secondaryFixed.withValues(alpha: 0.6),
            iconColor: colorScheme.secondary,
            title: 'Face Covered / Rollover Alert',
            subtitle:
                'High priority push notification & soft nursery chime alarm',
            value: rollover,
            enabled: masterActive,
            onChanged: onRolloverChanged,
          ),
          const SizedBox(height: 8),
          _ShieldToggleRow(
            icon: Icons.fence_rounded,
            iconBg: colorScheme.primaryFixed.withValues(alpha: 0.7),
            iconColor: colorScheme.primary,
            title: 'Crib Boundary Crossing',
            subtitle:
                'Alert if baby approaches crib edge, reaches rails, or stands',
            value: boundary,
            enabled: masterActive,
            onChanged: onBoundaryChanged,
          ),
          const SizedBox(height: 8),
          _ShieldToggleRow(
            icon: Icons.record_voice_over,
            iconBg: colorScheme.secondaryFixed.withValues(alpha: 0.6),
            iconColor: colorScheme.secondary,
            title: 'Crying & High Sound Alert',
            subtitle:
                'Triggers if nursery audio exceeds 65 dB for >5 seconds',
            value: sound,
            enabled: masterActive,
            onChanged: onSoundChanged,
          ),
          const SizedBox(height: 8),
          _ShieldToggleRow(
            icon: Icons.air,
            iconBg: colorScheme.primaryFixed.withValues(alpha: 0.7),
            iconColor: colorScheme.primary,
            title: 'Prolonged Inactivity Check',
            subtitle:
                'Gentle chime prompt if micro-motion is still for >20 sec',
            value: inactivity,
            enabled: masterActive,
            onChanged: onInactivityChanged,
          ),
        ],
      ),
    );
  }
}

class _ShieldToggleRow extends StatelessWidget {
  const _ShieldToggleRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AdaptiveSwitch(
            value: value,
            activeColor: colorScheme.primary,
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    );
  }
}

class _DetectionZoneCard extends StatelessWidget {
  const _DetectionZoneCard({required this.onEditBoundary});

  final VoidCallback onEditBoundary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.crop_free, color: colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Detection Zone Guard',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: onEditBoundary,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Edit Boundary',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Active monitoring is locked to baby Leo\'s mattress area. Wall toys and mobile rotations are excluded.',
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 170,
            width: double.infinity,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuDsAcwFnacdoHfvDg__n9-OSwKFx-wgNIZDr2oKhNMh2ts8K2Bouawt3aK4Vwk-35UoJRaB49Lem_6mfEgwhS7_IftKRg_ihZ2HuAEvjFPfQ5_qZdLBx2JGJmwAjAgWarAf_j22DE_QKFwbKbTMXtcXv0wWEBrKgp7UVRWu2lIhcvYar-gK4CmahWAUIAE7rhNQlBL8mZQjQ-k2bb_Vm_5Y3TIU-7AjwFJBxiAGqO5DD2rFqrTOy3w',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: colorScheme.inverseSurface,
                    child: const Center(
                      child: Icon(
                        Icons.crop_free,
                        color: Colors.white60,
                        size: 40,
                      ),
                    ),
                  ),
                ),
                Container(
                  color: colorScheme.primaryFixedDim.withValues(alpha: 0.15),
                ),
                CustomPaint(
                  painter: _CribBoundaryPainter(
                    accentColor: colorScheme.primary,
                    anchorFill: colorScheme.surface,
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lens, color: colorScheme.primary, size: 7),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Crib Mattress Area • 94% Coverage',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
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

class _SoundSettingsCard extends StatelessWidget {
  const _SoundSettingsCard({
    required this.selectedSound,
    required this.emergencyBreakthrough,
    required this.onSoundSelected,
    required this.onBreakthroughChanged,
  });

  final String selectedSound;
  final bool emergencyBreakthrough;
  final ValueChanged<String> onSoundSelected;
  final ValueChanged<bool> onBreakthroughChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.volume_up, color: colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Sound & Notification Alert',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ResponsiveColumns(
            minItemWidth: 140,
            maxColumns: 2,
            spacing: 10,
            runSpacing: 10,
            children: [
              _SoundOptionTile(
                icon: Icons.music_note,
                title: 'Gentle Chime',
                subtitle: 'Calming xylophone lullaby',
                selected: selectedSound == 'chime',
                accentColor: colorScheme.primary,
                selectedBg: colorScheme.primaryFixed.withValues(alpha: 0.45),
                onTap: () => onSoundSelected('chime'),
              ),
              _SoundOptionTile(
                icon: Icons.campaign_outlined,
                title: 'Loud Siren (Urgent)',
                subtitle: 'Continuous assertive alarm',
                selected: selectedSound == 'siren',
                accentColor: colorScheme.secondary,
                selectedBg: colorScheme.secondaryFixed.withValues(alpha: 0.45),
                onTap: () => onSoundSelected('siren'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colorScheme.secondaryFixed.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.ring_volume,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency Breakthrough',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        'Rings parent phone even in Silent or Sleep focus',
                        style: TextStyle(
                          fontSize: 11,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AdaptiveSwitch(
                  value: emergencyBreakthrough,
                  activeColor: colorScheme.secondary,
                  onChanged: onBreakthroughChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SoundOptionTile extends StatelessWidget {
  const _SoundOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.accentColor,
    required this.selectedBg,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final Color accentColor;
  final Color selectedBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? selectedBg : colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? accentColor : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: accentColor, size: 18),
                Icon(
                  selected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: accentColor,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentGuardEventsCard extends StatelessWidget {
  const _RecentGuardEventsCard({
    required this.events,
    required this.sortOrder,
  });

  final List<_GuardEventEntry> events;
  final AlarmLogSortOrder sortOrder;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final sortText =
        sortOrder == AlarmLogSortOrder.newest ? 'Newest' : 'Priority';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.history_toggle_off,
                color: colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Recent Guard Events',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '24h • $sortText',
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < events.length; i++) ...[
            _GuardLogItem(entry: events[i]),
            if (i < events.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _GuardLogItem extends StatelessWidget {
  const _GuardLogItem({required this.entry});

  final _GuardEventEntry entry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent =
        entry.isHighPriority ? colorScheme.secondary : colorScheme.primary;
    final bg = (entry.isHighPriority
            ? colorScheme.secondaryFixed
            : colorScheme.primaryFixed)
        .withValues(alpha: 0.6);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(entry.icon, color: accent, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      entry.time,
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  entry.detail,
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: accent,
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

class _CribBoundaryPainter extends CustomPainter {
  const _CribBoundaryPainter({
    required this.accentColor,
    required this.anchorFill,
  });

  final Color accentColor;
  final Color anchorFill;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final p1 = Offset(w * 0.12, h * 0.16);
    final p2 = Offset(w * 0.88, h * 0.16);
    final p3 = Offset(w * 0.92, h * 0.84);
    final p4 = Offset(w * 0.08, h * 0.84);

    final polyPath = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..lineTo(p4.dx, p4.dy)
      ..close();

    canvas.drawPath(
      polyPath,
      Paint()
        ..color = accentColor.withValues(alpha: 0.22)
        ..style = PaintingStyle.fill,
    );

    final strokePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    _drawDashedPolygon(canvas, [p1, p2, p3, p4], strokePaint);

    for (final p in [p1, p2, p3, p4]) {
      canvas.drawCircle(p, 5, Paint()..color = anchorFill);
      canvas.drawCircle(p, 5, strokePaint);
    }
  }

  void _drawDashedPolygon(Canvas canvas, List<Offset> points, Paint paint) {
    for (int i = 0; i < points.length; i++) {
      final start = points[i];
      final end = points[(i + 1) % points.length];
      _drawDashedLine(canvas, start, end, paint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final distance = (p2 - p1).distance;
    const dashLength = 5.0;
    const dashSpace = 4.0;
    double current = 0;
    final normal = (p2 - p1) / distance;

    while (current < distance) {
      final start = p1 + normal * current;
      final endDistance =
          (current + dashLength < distance) ? current + dashLength : distance;
      final end = p1 + normal * endDistance;
      canvas.drawLine(start, end, paint);
      current += dashLength + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _CribBoundaryPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor ||
      oldDelegate.anchorFill != anchorFill;
}
