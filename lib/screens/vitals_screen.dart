import 'dart:math';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import '../widgets/custom_sparkline.dart';
import '../widgets/responsive_layout.dart';

enum VitalsSortOrder { newest, oldest, highestTemp, lowestTemp }

class _VitalLogEntry {
  const _VitalLogEntry({
    required this.time,
    required this.minutesFromMidnight,
    required this.contextTag,
    required this.note,
    required this.tempValue,
    required this.status,
    required this.isElevated,
    required this.icon,
  });

  final String time;
  final int minutesFromMidnight;
  final String contextTag;
  final String note;
  final double tempValue;
  final String status;
  final bool isElevated;
  final IconData icon;
}

class VitalsScreen extends StatefulWidget {
  const VitalsScreen({
    super.key,
    this.sortOrder = VitalsSortOrder.newest,
  });

  final VitalsSortOrder sortOrder;

  @override
  State<VitalsScreen> createState() => VitalsScreenState();
}

class VitalsScreenState extends State<VitalsScreen> {
  double _scrubHour = 14.25;
  bool _alertsMasterActive = true;
  double _highFeverThreshold = 38.0;
  double _lowHypoThreshold = 35.8;

  static const List<_VitalLogEntry> _baseLogs = [
    _VitalLogEntry(
      time: '14:15',
      minutesFromMidnight: 14 * 60 + 15,
      contextTag: 'Post-nap',
      note: 'Calm breathing • Dry swaddle',
      tempValue: 36.9,
      status: 'Normal',
      isElevated: false,
      icon: Icons.bedtime,
    ),
    _VitalLogEntry(
      time: '11:30',
      minutesFromMidnight: 11 * 60 + 30,
      contextTag: 'After nursing',
      note: 'Mild post-prandial thermal elevation',
      tempValue: 37.1,
      status: 'Slight Rise',
      isElevated: true,
      icon: Icons.restaurant,
    ),
    _VitalLogEntry(
      time: '08:00',
      minutesFromMidnight: 8 * 60,
      contextTag: 'Morning wake',
      note: 'Awake & content in bassinet',
      tempValue: 36.7,
      status: 'Normal',
      isElevated: false,
      icon: Icons.wb_sunny,
    ),
  ];

  String _formatScrubTime(double hourVal) {
    final hours = hourVal.floor();
    final minutes = ((hourVal - hours) * 60).round();
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  double _getCalculatedTemp(double hourVal) {
    return (36.6 + sin((hourVal - 8) / 3.8) * 0.4).clamp(36.4, 37.3);
  }

  List<_VitalLogEntry> get _sortedLogs {
    final copy = List<_VitalLogEntry>.of(_baseLogs);
    switch (widget.sortOrder) {
      case VitalsSortOrder.newest:
        copy.sort((a, b) => b.minutesFromMidnight.compareTo(a.minutesFromMidnight));
      case VitalsSortOrder.oldest:
        copy.sort((a, b) => a.minutesFromMidnight.compareTo(b.minutesFromMidnight));
      case VitalsSortOrder.highestTemp:
        copy.sort((a, b) => b.tempValue.compareTo(a.tempValue));
      case VitalsSortOrder.lowestTemp:
        copy.sort((a, b) => a.tempValue.compareTo(b.tempValue));
    }
    return copy;
  }

  void showTogChartDialog() {
    AdaptiveAlertDialog.show(
      context: context,
      title: 'AAP TOG Guide',
      icon: PlatformInfo.isIOS26OrHigher() ? 'tshirt.fill' : Icons.checkroom,
      iconColor: Theme.of(context).colorScheme.primary,
      message:
          '• 24°C+ (Warm): 0.5 TOG (Bodysuit or diaper only)\n'
          '• 20–24°C (Ideal): 1.0 TOG (Long-sleeve bodysuit + 1.0 TOG sack)\n'
          '• 16–20°C (Cool): 2.5 TOG (Long-sleeve bodysuit + sleeper + 2.5 TOG)\n\n'
          'Never use loose blankets or head coverings during crib sleep.',
      actions: [
        AlertAction(
          title: 'Understood',
          style: AlertActionStyle.primary,
          onPressed: () {},
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentScrubbedTemp = _getCalculatedTemp(_scrubHour).toStringAsFixed(1);

    return ResponsiveScrollBody(
      children: [
        const _SensorCalibrationPill(),
        const SizedBox(height: 16),
        const _HeroTempCard(),
        const SizedBox(height: 16),
        const _AmbientConditionsGrid(),
        const SizedBox(height: 16),
        _ThermalArcCard(
          scrubHour: _scrubHour,
          formattedTime: _formatScrubTime(_scrubHour),
          scrubbedTemp: currentScrubbedTemp,
          onScrubChanged: (v) => setState(() => _scrubHour = v),
        ),
        const SizedBox(height: 16),
        _FeverAlertsCard(
          masterActive: _alertsMasterActive,
          highFeverThreshold: _highFeverThreshold,
          lowHypoThreshold: _lowHypoThreshold,
          onMasterChanged: (v) => setState(() => _alertsMasterActive = v),
          onHighChanged: (v) => setState(() => _highFeverThreshold = v),
          onLowChanged: (v) => setState(() => _lowHypoThreshold = v),
        ),
        const SizedBox(height: 16),
        _HistoricalLogsSection(
          logs: _sortedLogs,
          sortOrder: widget.sortOrder,
        ),
        const SizedBox(height: 16),
        _PediatricAdvisoryCard(onReadTogChart: showTogChartDialog),
      ],
    );
  }
}

class _SensorCalibrationPill extends StatelessWidget {
  const _SensorCalibrationPill();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(Icons.sensors, color: colorScheme.primary, size: 19),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Forehead infrared sensor active',
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  '±0.1°C',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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

class _HeroTempCard extends StatelessWidget {
  const _HeroTempCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -24,
            right: -24,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primaryFixed.withValues(alpha: 0.35),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BABY LEO\'S CORE TEMP',
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '36.9',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              letterSpacing: -1.2,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '°C',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryFixed.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified,
                          color: colorScheme.onPrimaryFixed,
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Optimal & Healthy',
                          style: TextStyle(
                            color: colorScheme.onPrimaryFixed,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.favorite,
                        color: colorScheme.primary,
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Resting Comfort',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: colorScheme.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Gentle skin rhythm detected',
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Synced now',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmbientConditionsGrid extends StatelessWidget {
  const _AmbientConditionsGrid();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ResponsiveColumns(
      minItemWidth: 150,
      maxColumns: 2,
      spacing: 12,
      runSpacing: 12,
      children: [
        _AmbientMetricCard(
          icon: Icons.home_outlined,
          iconBg: colorScheme.secondaryFixed,
          iconColor: colorScheme.secondary,
          badgeText: 'Ideal',
          badgeBg: colorScheme.secondaryFixed.withValues(alpha: 0.6),
          badgeTextColor: colorScheme.secondary,
          title: 'Nursery Room',
          value: '21.4',
          unit: '°C',
          footnote: 'Target: 20.0° - 22.2°C',
        ),
        _AmbientMetricCard(
          icon: Icons.water_drop_outlined,
          iconBg: colorScheme.primaryFixed,
          iconColor: colorScheme.primary,
          badgeText: 'Comfort',
          badgeBg: colorScheme.primaryFixed.withValues(alpha: 0.6),
          badgeTextColor: colorScheme.onPrimaryFixed,
          title: 'Air Humidity',
          value: '50',
          unit: '%',
          footnote: 'Recommended: 45 - 55%',
        ),
      ],
    );
  }
}

class _AmbientMetricCard extends StatelessWidget {
  const _AmbientMetricCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeTextColor,
    required this.title,
    required this.value,
    required this.unit,
    required this.footnote,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String badgeText;
  final Color badgeBg;
  final Color badgeTextColor;
  final String title;
  final String value;
  final String unit;
  final String footnote;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            footnote,
            style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ThermalArcCard extends StatelessWidget {
  const _ThermalArcCard({
    required this.scrubHour,
    required this.formattedTime,
    required this.scrubbedTemp,
    required this.onScrubChanged,
  });

  final double scrubHour;
  final String formattedTime;
  final String scrubbedTemp;
  final ValueChanged<double> onScrubChanged;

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
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '24-Hour Thermal Arc',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'Interactive diurnal curve with safe zone',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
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
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Safe 36.5 - 37.3°C',
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule,
                        color: colorScheme.primary,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Scrub: $formattedTime',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Reading: $scrubbedTemp°C',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 130,
            width: double.infinity,
            child: CustomPaint(painter: ThermalArcPainter(scrubHour: scrubHour)),
          ),
          AdaptiveSlider(
            value: scrubHour,
            min: 0.0,
            max: 24.0,
            activeColor: colorScheme.primary,
            onChanged: onScrubChanged,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final label in const ['00:00', '06:00', '12:00', '18:00', '24:00'])
                  Text(
                    label,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 11,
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

class _FeverAlertsCard extends StatelessWidget {
  const _FeverAlertsCard({
    required this.masterActive,
    required this.highFeverThreshold,
    required this.lowHypoThreshold,
    required this.onMasterChanged,
    required this.onHighChanged,
    required this.onLowChanged,
  });

  final bool masterActive;
  final double highFeverThreshold;
  final double lowHypoThreshold;
  final ValueChanged<bool> onMasterChanged;
  final ValueChanged<double> onHighChanged;
  final ValueChanged<double> onLowChanged;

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
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_active,
                  color: colorScheme.onSecondaryContainer,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guardian Alerts',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Gentle chime & notification bounds',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AdaptiveSwitch(
                value: masterActive,
                activeColor: colorScheme.primary,
                onChanged: onMasterChanged,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _ThresholdSliderTile(
            icon: Icons.local_fire_department,
            accentColor: colorScheme.secondary,
            badgeBg: colorScheme.secondaryContainer.withValues(alpha: 0.5),
            title: 'High Fever Alert',
            valueLabel: '${highFeverThreshold.toStringAsFixed(1)}°C',
            minLabel: '37.5°C Mild Warmth',
            maxLabel: '39.0°C High Fever',
            value: highFeverThreshold,
            min: 37.5,
            max: 39.0,
            divisions: 15,
            onChanged: masterActive ? onHighChanged : null,
          ),
          const SizedBox(height: 10),
          _ThresholdSliderTile(
            icon: Icons.ac_unit,
            accentColor: colorScheme.primary,
            badgeBg: colorScheme.primaryFixed,
            title: 'Hypothermia Bound',
            valueLabel: '${lowHypoThreshold.toStringAsFixed(1)}°C',
            minLabel: '35.0°C Chill Warning',
            maxLabel: '36.4°C Cool Base',
            value: lowHypoThreshold,
            min: 35.0,
            max: 36.4,
            divisions: 14,
            onChanged: masterActive ? onLowChanged : null,
          ),
        ],
      ),
    );
  }
}

class _ThresholdSliderTile extends StatelessWidget {
  const _ThresholdSliderTile({
    required this.icon,
    required this.accentColor,
    required this.badgeBg,
    required this.title,
    required this.valueLabel,
    required this.minLabel,
    required this.maxLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final IconData icon;
  final Color accentColor;
  final Color badgeBg;
  final String title;
  final String valueLabel;
  final String minLabel;
  final String maxLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  valueLabel,
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          AdaptiveSlider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: accentColor,
            onChanged: onChanged,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  minLabel,
                  style: TextStyle(
                    fontSize: 10,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  maxLabel,
                  style: TextStyle(
                    fontSize: 10,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoricalLogsSection extends StatelessWidget {
  const _HistoricalLogsSection({
    required this.logs,
    required this.sortOrder,
  });

  final List<_VitalLogEntry> logs;
  final VitalsSortOrder sortOrder;

  String get _sortBadge {
    switch (sortOrder) {
      case VitalsSortOrder.newest:
        return 'Newest';
      case VitalsSortOrder.oldest:
        return 'Oldest';
      case VitalsSortOrder.highestTemp:
        return 'Highest °C';
      case VitalsSortOrder.lowestTemp:
        return 'Lowest °C';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Logged Today',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${logs.length} Readouts • $_sortBadge',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final entry in logs) ...[
          _VitalLogCard(entry: entry),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _VitalLogCard extends StatelessWidget {
  const _VitalLogCard({required this.entry});

  final _VitalLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = entry.isElevated ? colorScheme.secondary : colorScheme.primary;
    final bg = entry.isElevated
        ? colorScheme.secondaryContainer.withValues(alpha: 0.6)
        : colorScheme.primaryFixed;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(entry.icon, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      entry.time,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '• ${entry.contextTag}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  entry.note,
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.tempValue.toStringAsFixed(1)}°C',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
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
        ],
      ),
    );
  }
}

class _PediatricAdvisoryCard extends StatelessWidget {
  const _PediatricAdvisoryCard({required this.onReadTogChart});

  final VoidCallback onReadTogChart;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: colorScheme.surfaceContainerLowest,
                child: Icon(
                  Icons.medical_services_rounded,
                  color: colorScheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pediatric Sleep Advisory',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Safe dressing for 21.4°C Nursery',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ResponsiveColumns(
            minItemWidth: 150,
            maxColumns: 2,
            spacing: 10,
            runSpacing: 10,
            children: [
              _AdvisoryTipTile(
                icon: Icons.checkroom,
                accentColor: colorScheme.primary,
                title: '1.0 TOG Sack',
                body: 'Recommended standard layer over long-sleeve cotton bodysuit.',
              ),
              _AdvisoryTipTile(
                icon: Icons.shield_outlined,
                accentColor: colorScheme.secondary,
                title: 'No Hats Indoors',
                body: 'Babies regulate heat primarily through their forehead & crown.',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.info_outline, color: colorScheme.primary, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'AAP Safe Sleep Certified',
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onReadTogChart,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Read TOG Chart',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdvisoryTipTile extends StatelessWidget {
  const _AdvisoryTipTile({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 16),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 11,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
