import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_sparkline.dart';

class VitalsScreen extends StatefulWidget {
  const VitalsScreen({super.key});

  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  double _scrubHour = 14.25; // 14:15
  bool _alertsMasterActive = true;
  double _highFeverThreshold = 38.0;
  double _lowHypoThreshold = 35.8;

  String _formatScrubTime(double hourVal) {
    final hours = hourVal.floor();
    final minutes = ((hourVal - hours) * 60).round();
    final hStr = hours.toString().padLeft(2, '0');
    final mStr = minutes.toString().padLeft(2, '0');
    return '$hStr:$mStr';
  }

  double _getCalculatedTemp(double hourVal) {
    final temp = 36.6 + sin((hourVal - 8) / 3.8) * 0.4;
    return temp.clamp(36.4, 37.3);
  }

  void _showTogChartDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LullabyColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.checkroom, color: LullabyColors.primary),
            SizedBox(width: 8),
            Text('AAP TOG Guide', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thermal Overall Grade (TOG) measures how well a baby sleep sack retains heat:',
              style: TextStyle(fontSize: 13, color: LullabyColors.onSurfaceVariant),
            ),
            SizedBox(height: 12),
            Text('• 24°C+ (Warm): 0.5 TOG (Bodysuit or diaper only)', style: TextStyle(fontSize: 13)),
            SizedBox(height: 6),
            Text('• 20 - 24°C (Ideal): 1.0 TOG (Long-sleeve bodysuit + 1.0 TOG sack)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('• 16 - 20°C (Cool): 2.5 TOG (Long-sleeve bodysuit + sleeper + 2.5 TOG)', style: TextStyle(fontSize: 13)),
            SizedBox(height: 12),
            Text(
              'Never use loose blankets or head coverings during crib sleep to prevent overheating and suffocation risks.',
              style: TextStyle(fontSize: 12, color: LullabyColors.error),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Understood', style: TextStyle(color: LullabyColors.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentScrubbedTemp = _getCalculatedTemp(_scrubHour).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Sensor Calibration Pill
        _buildSensorCalibrationPill(),
        const SizedBox(height: 16),

        // Primary Baby Temp Hero Card
        _buildHeroTempCard(),
        const SizedBox(height: 16),

        // Ambient Nursery Conditions (Room Temp + Humidity)
        _buildAmbientGrid(),
        const SizedBox(height: 16),

        // 24-Hour Continuous Temperature Graph with Interactive Hour Scrub
        _buildThermalArcGraph(currentScrubbedTemp),
        const SizedBox(height: 16),

        // Fever Alert Threshold Controls
        _buildFeverAlertsCard(),
        const SizedBox(height: 16),

        // Historical Log Cards For Today
        _buildHistoricalLogs(),
        const SizedBox(height: 16),

        // Pediatric Sleep Advisory & TOG Recommendation Card
        _buildPediatricAdvisory(context),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSensorCalibrationPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.sensors, color: LullabyColors.primary, size: 19),
              SizedBox(width: 8),
              Text(
                'Forehead infrared sensor active',
                style: TextStyle(
                  color: LullabyColors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: LullabyColors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: LullabyColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                const Text(
                  '±0.1°C',
                  style: TextStyle(
                    color: LullabyColors.onSurfaceVariant,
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

  Widget _buildHeroTempCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2A3633).withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Soft decorative glow in top right
          Positioned(
            top: -24,
            right: -24,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: LullabyColors.primaryFixed.withValues(alpha: 0.35),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BABY LEO\'S CORE TEMP',
                        style: TextStyle(
                          color: LullabyColors.onSurfaceVariant,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '36.9',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: LullabyColors.onSurface,
                              letterSpacing: -1.2,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            '°C',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: LullabyColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: LullabyColors.primaryFixed.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified, color: LullabyColors.onPrimaryFixed, size: 16),
                        SizedBox(width: 5),
                        Text(
                          'Optimal & Healthy',
                          style: TextStyle(
                            color: LullabyColors.onPrimaryFixed,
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
              // Resting Comfort Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: LullabyColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.favorite,
                              color: LullabyColors.primary, size: 17),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Resting Comfort',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: LullabyColors.onSurface,
                              ),
                            ),
                            Text(
                              'Gentle skin rhythm detected',
                              style: TextStyle(
                                fontSize: 11,
                                color: LullabyColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Text(
                      'Synced now',
                      style: TextStyle(
                        color: LullabyColors.primary,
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

  Widget _buildAmbientGrid() {
    return Row(
      children: [
        // Room Temp
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LullabyColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2A3633).withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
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
                      decoration: const BoxDecoration(
                        color: LullabyColors.secondaryFixed,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.home_outlined,
                          color: LullabyColors.secondary, size: 18),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: LullabyColors.secondaryFixed.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Ideal',
                        style: TextStyle(
                          color: LullabyColors.secondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Nursery Room',
                  style: TextStyle(
                    color: LullabyColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '21.4',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: LullabyColors.onSurface,
                      ),
                    ),
                    SizedBox(width: 2),
                    Text(
                      '°C',
                      style: TextStyle(
                        fontSize: 14,
                        color: LullabyColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Target: 20.0° - 22.2°C',
                  style: TextStyle(
                    fontSize: 11,
                    color: LullabyColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Humidity
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LullabyColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2A3633).withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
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
                      decoration: const BoxDecoration(
                        color: LullabyColors.primaryFixed,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.water_drop_outlined,
                          color: LullabyColors.primary, size: 18),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: LullabyColors.primaryFixed.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Comfort',
                        style: TextStyle(
                          color: LullabyColors.onPrimaryFixed,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Air Humidity',
                  style: TextStyle(
                    color: LullabyColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '50',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: LullabyColors.onSurface,
                      ),
                    ),
                    SizedBox(width: 2),
                    Text(
                      '%',
                      style: TextStyle(
                        fontSize: 14,
                        color: LullabyColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Recommended: 45 - 55%',
                  style: TextStyle(
                    fontSize: 11,
                    color: LullabyColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThermalArcGraph(String currentScrubbedTemp) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2A3633).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '24-Hour Thermal Arc',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: LullabyColors.onSurface,
                      ),
                    ),
                    Text(
                      'Interactive diurnal curve with safe zone',
                      style: TextStyle(
                        fontSize: 12,
                        color: LullabyColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LullabyColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: LullabyColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Safe 36.5 - 37.3°C',
                      style: TextStyle(
                        color: LullabyColors.onSurfaceVariant,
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

          // Interactive Inspector Readout Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: LullabyColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.schedule,
                        color: LullabyColors.primary, size: 16),
                    const SizedBox(width: 6),
                    const Text('Scrub point: ',
                        style: TextStyle(
                            fontSize: 12,
                            color: LullabyColors.onSurfaceVariant)),
                    Text(
                      _formatScrubTime(_scrubHour),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: LullabyColors.onSurface,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Text('Reading: ',
                        style: TextStyle(
                            fontSize: 12,
                            color: LullabyColors.onSurfaceVariant)),
                    Text(
                      '$currentScrubbedTemp°C',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: LullabyColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Chart Canvas
          SizedBox(
            height: 130,
            width: double.infinity,
            child: CustomPaint(
              painter: ThermalArcPainter(scrubHour: _scrubHour),
            ),
          ),

          // Scrubber Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: LullabyColors.primary,
              inactiveTrackColor: LullabyColors.surfaceContainer,
              thumbColor: LullabyColors.primary,
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: _scrubHour,
              min: 0.0,
              max: 24.0,
              onChanged: (val) {
                setState(() => _scrubHour = val);
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('00:00',
                    style: TextStyle(
                        color: LullabyColors.onSurfaceVariant, fontSize: 11)),
                Text('06:00',
                    style: TextStyle(
                        color: LullabyColors.onSurfaceVariant, fontSize: 11)),
                Text('12:00',
                    style: TextStyle(
                        color: LullabyColors.onSurfaceVariant, fontSize: 11)),
                Text('18:00',
                    style: TextStyle(
                        color: LullabyColors.onSurfaceVariant, fontSize: 11)),
                Text('24:00',
                    style: TextStyle(
                        color: LullabyColors.onSurfaceVariant, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeverAlertsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2A3633).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: LullabyColors.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.notifications_active,
                          color: LullabyColors.onSecondaryContainer, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Guardian Alerts',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: LullabyColors.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Gentle chime & notification bounds',
                            style: TextStyle(
                              fontSize: 12,
                              color: LullabyColors.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: _alertsMasterActive,
                activeTrackColor: LullabyColors.primary,
                thumbColor:
                    WidgetStateProperty.all(LullabyColors.surfaceContainerLowest),
                onChanged: (val) {
                  setState(() => _alertsMasterActive = val);
                },
              ),
            ],
          ),
          const SizedBox(height: 14),

          // High Fever Alert
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LullabyColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.local_fire_department,
                            color: LullabyColors.secondary, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'High Fever Alert',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: LullabyColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: LullabyColors.secondaryContainer
                            .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_highFeverThreshold.toStringAsFixed(1)}°C',
                        style: const TextStyle(
                          color: LullabyColors.secondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: LullabyColors.secondary,
                    thumbColor: LullabyColors.secondary,
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: _highFeverThreshold,
                    min: 37.5,
                    max: 39.0,
                    divisions: 15,
                    onChanged: _alertsMasterActive
                        ? (v) => setState(() => _highFeverThreshold = v)
                        : null,
                  ),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('37.5°C Mild Warmth',
                        style: TextStyle(
                            fontSize: 10,
                            color: LullabyColors.onSurfaceVariant)),
                    Text('39.0°C High Fever',
                        style: TextStyle(
                            fontSize: 10,
                            color: LullabyColors.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Low Hypo Alert
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LullabyColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.ac_unit,
                            color: LullabyColors.primary, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Hypothermia Bound',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: LullabyColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: LullabyColors.primaryFixed,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_lowHypoThreshold.toStringAsFixed(1)}°C',
                        style: const TextStyle(
                          color: LullabyColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: LullabyColors.primary,
                    thumbColor: LullabyColors.primary,
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: _lowHypoThreshold,
                    min: 35.0,
                    max: 36.4,
                    divisions: 14,
                    onChanged: _alertsMasterActive
                        ? (v) => setState(() => _lowHypoThreshold = v)
                        : null,
                  ),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('35.0°C Chill Warning',
                        style: TextStyle(
                            fontSize: 10,
                            color: LullabyColors.onSurfaceVariant)),
                    Text('36.4°C Cool Base',
                        style: TextStyle(
                            fontSize: 10,
                            color: LullabyColors.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoricalLogs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Logged Today',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: LullabyColors.onSurface,
                ),
              ),
              Text(
                '3 Readouts',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: LullabyColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _buildLogCard(
          time: '14:15',
          contextTag: 'Post-nap',
          note: 'Calm breathing • Dry swaddle',
          temp: '36.9°C',
          status: 'Normal',
          statusColor: LullabyColors.primary,
          icon: Icons.bedtime,
          iconBg: LullabyColors.primaryFixed,
          iconColor: LullabyColors.primary,
        ),
        const SizedBox(height: 8),
        _buildLogCard(
          time: '11:30',
          contextTag: 'After nursing',
          note: 'Mild post-prandial thermal elevation',
          temp: '37.1°C',
          status: 'Slight Rise',
          statusColor: LullabyColors.secondary,
          icon: Icons.restaurant,
          iconBg: LullabyColors.secondaryContainer.withValues(alpha: 0.6),
          iconColor: LullabyColors.secondary,
        ),
        const SizedBox(height: 8),
        _buildLogCard(
          time: '08:00',
          contextTag: 'Morning wake',
          note: 'Awake & content in bassinet',
          temp: '36.7°C',
          status: 'Normal',
          statusColor: LullabyColors.primary,
          icon: Icons.wb_sunny,
          iconBg: LullabyColors.primaryFixed,
          iconColor: LullabyColors.primary,
        ),
      ],
    );
  }

  Widget _buildLogCard({
    required String time,
    required String contextTag,
    required String note,
    required String temp,
    required String status,
    required Color statusColor,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2A3633).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            time,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: LullabyColors.onSurface,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '• $contextTag',
                              style: const TextStyle(
                                fontSize: 12,
                                color: LullabyColors.onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        note,
                        style: const TextStyle(
                          fontSize: 11,
                          color: LullabyColors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                temp,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: LullabyColors.onSurface,
                ),
              ),
              Text(
                status,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPediatricAdvisory(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: LullabyColors.surfaceContainerLowest,
                child: Icon(Icons.medical_services_rounded,
                    color: LullabyColors.primary, size: 20),
              ),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pediatric Sleep Advisory',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: LullabyColors.onSurface,
                    ),
                  ),
                  Text(
                    'Safe dressing for 21.4°C Nursery',
                    style: TextStyle(
                      fontSize: 12,
                      color: LullabyColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LullabyColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.checkroom,
                              color: LullabyColors.primary, size: 16),
                          SizedBox(width: 5),
                          Text(
                            '1.0 TOG Sack',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: LullabyColors.primary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Recommended standard layer over long-sleeve cotton bodysuit.',
                        style: TextStyle(
                          fontSize: 11,
                          color: LullabyColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LullabyColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.shield_outlined,
                              color: LullabyColors.secondary, size: 16),
                          SizedBox(width: 5),
                          Text(
                            'No Hats Indoors',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: LullabyColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Babies regulate heat primarily through their forehead & crown.',
                        style: TextStyle(
                          fontSize: 11,
                          color: LullabyColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: LullabyColors.primary, size: 16),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'AAP Safe Sleep Certified',
                        style: TextStyle(
                          fontSize: 11,
                          color: LullabyColors.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => _showTogChartDialog(context),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Read Tog Chart',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: LullabyColors.primary,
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
