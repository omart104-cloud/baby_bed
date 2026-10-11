import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MotionAlarmScreen extends StatefulWidget {
  const MotionAlarmScreen({super.key});

  @override
  State<MotionAlarmScreen> createState() => _MotionAlarmScreenState();
}

class _MotionAlarmScreenState extends State<MotionAlarmScreen> {
  bool _masterGuardActive = true;
  String _sensitivity = 'Medium'; // 'Low', 'Medium', 'High'

  bool _alertRollover = true;
  bool _alertBoundary = true;
  bool _alertSound = true;
  bool _alertInactivity = true;

  String _selectedSound = 'chime'; // 'chime', 'siren'
  bool _emergencyBreakthrough = true;

  int get _activeShieldsCount {
    int count = 0;
    if (_alertRollover) count++;
    if (_alertBoundary) count++;
    if (_alertSound) count++;
    if (_alertInactivity) count++;
    return count;
  }

  void _showBoundaryEditorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LullabyColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.crop_free, color: LullabyColors.primary),
            SizedBox(width: 8),
            Text('Adjust Crib Boundary', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Drag the 4 corner anchors on the overhead crib feed to recalibrate Leo\'s mattress perimeter. Anything outside this trapezoid boundary (e.g. mobiles, wall art, parent arms) will be filtered out.',
          style: TextStyle(fontSize: 13, color: LullabyColors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LullabyColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Mattress boundary recalibrated & saved.')),
              );
            },
            child: const Text('Save Boundary'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Main Alarm Status Card
        _buildMasterAlarmCard(),
        const SizedBox(height: 16),

        // Sensitivity Level Control
        _buildSensitivityCard(),
        const SizedBox(height: 16),

        // Smart Detection Types Toggles
        _buildSmartShieldsCard(),
        const SizedBox(height: 16),

        // Detection Zone Configurator
        _buildDetectionZoneCard(context),
        const SizedBox(height: 16),

        // Alarm Sound & Sound Machine Settings
        _buildSoundSettingsCard(),
        const SizedBox(height: 16),

        // Recent Alarm Logs
        _buildRecentEventsCard(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildMasterAlarmCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: LullabyColors.primaryFixed.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _masterGuardActive
                          ? Icons.verified_user_rounded
                          : Icons.shield_outlined,
                      color: LullabyColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CRIB SECURITY',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: LullabyColors.primary,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _masterGuardActive
                            ? 'Motion Guard: ACTIVE'
                            : 'Motion Guard: PAUSED',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: LullabyColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Switch(
                value: _masterGuardActive,
                activeTrackColor: LullabyColors.primary,
                thumbColor:
                    WidgetStateProperty.all(LullabyColors.surfaceContainerLowest),
                onChanged: (val) {
                  setState(() => _masterGuardActive = val);
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Soft reassurance badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: LullabyColors.primaryFixed.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.spa, color: LullabyColors.primary, size: 16),
                SizedBox(width: 6),
                Text(
                  'Guarding crib boundaries & posture gently',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: LullabyColors.onPrimaryFixed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensitivityCard() {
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
              const Row(
                children: [
                  Icon(Icons.tune, color: LullabyColors.primary, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Detection Sensitivity',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: LullabyColors.onSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LullabyColors.primaryFixed.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _sensitivity == 'Medium'
                      ? 'Medium (Recommended)'
                      : _sensitivity,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: LullabyColors.onPrimaryFixed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Ignores tiny chest rises from breathing, triggers only on posture shifts, restless turning, and rollover.',
            style: TextStyle(
              fontSize: 12,
              color: LullabyColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          // Custom Segmented Pill Selector
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: LullabyColors.surfaceContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                _buildSensitivityOption('Low'),
                _buildSensitivityOption('Medium'),
                _buildSensitivityOption('High'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensitivityOption(String label) {
    final isSelected = _sensitivity == label;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _sensitivity = label),
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    )
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? LullabyColors.onSurface
                    : LullabyColors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmartShieldsCard() {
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
              const Row(
                children: [
                  Icon(Icons.radar, color: LullabyColors.primary, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Smart Detection Shields',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: LullabyColors.onSurface,
                    ),
                  ),
                ],
              ),
              Text(
                '$_activeShieldsCount Active',
                style: const TextStyle(
                  fontSize: 12,
                  color: LullabyColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Shield 1
          _buildShieldItem(
            icon: Icons.screen_rotation_alt,
            iconBg: LullabyColors.secondaryFixed.withValues(alpha: 0.6),
            iconColor: LullabyColors.secondary,
            title: 'Face Covered / Rollover Alert',
            subtitle: 'High priority push notification & soft nursery chime alarm',
            value: _alertRollover,
            onChanged: (v) => setState(() => _alertRollover = v),
          ),
          const SizedBox(height: 8),
          // Shield 2
          _buildShieldItem(
            icon: Icons.fence_rounded,
            iconBg: LullabyColors.primaryFixed.withValues(alpha: 0.7),
            iconColor: LullabyColors.primary,
            title: 'Crib Boundary Crossing',
            subtitle: 'Alert if baby approaches crib edge, reaches rails, or stands',
            value: _alertBoundary,
            onChanged: (v) => setState(() => _alertBoundary = v),
          ),
          const SizedBox(height: 8),
          // Shield 3
          _buildShieldItem(
            icon: Icons.record_voice_over,
            iconBg: LullabyColors.secondaryFixed.withValues(alpha: 0.6),
            iconColor: LullabyColors.secondary,
            title: 'Crying & High Sound Alert',
            subtitle: 'Triggers if nursery audio exceeds 65 dB for >5 seconds',
            value: _alertSound,
            onChanged: (v) => setState(() => _alertSound = v),
          ),
          const SizedBox(height: 8),
          // Shield 4
          _buildShieldItem(
            icon: Icons.air,
            iconBg: LullabyColors.primaryFixed.withValues(alpha: 0.7),
            iconColor: LullabyColors.primary,
            title: 'Prolonged Inactivity Check',
            subtitle: 'Gentle chime prompt if micro-motion is still for >20 sec',
            value: _alertInactivity,
            onChanged: (v) => setState(() => _alertInactivity = v),
          ),
        ],
      ),
    );
  }

  Widget _buildShieldItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: LullabyColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: LullabyColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.85,
            child: Switch(
              value: value,
              activeTrackColor: LullabyColors.primary,
              thumbColor:
                  WidgetStateProperty.all(LullabyColors.surfaceContainerLowest),
              onChanged: _masterGuardActive ? onChanged : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionZoneCard(BuildContext context) {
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
                child: Row(
                  children: [
                    Icon(Icons.crop_free, color: LullabyColors.primary, size: 20),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Detection Zone Guard',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: LullabyColors.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => _showBoundaryEditorDialog(context),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Edit Boundary',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: LullabyColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Active monitoring is locked to baby Leo\'s mattress area. Wall toys and mobile rotations are excluded.',
            style: TextStyle(
              fontSize: 12,
              color: LullabyColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          // Interactive Crib Diagram Viewport
          Container(
            height: 170,
            width: double.infinity,
            decoration: BoxDecoration(
              color: LullabyColors.surfaceContainer,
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
                    color: const Color(0xFF333C37),
                    child: const Center(
                      child: Icon(Icons.crop_free, color: Colors.white60, size: 40),
                    ),
                  ),
                ),
                // Frosted scrim
                Container(
                  color: LullabyColors.primaryFixedDim.withValues(alpha: 0.15),
                ),
                // Mattress zone overlay
                CustomPaint(
                  painter: _CribBoundaryPainter(),
                ),
                // Center Tag
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lens, color: LullabyColors.primary, size: 7),
                        SizedBox(width: 6),
                        Text(
                          'Crib Mattress Area • 94% Coverage',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: LullabyColors.onSurface,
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

  Widget _buildSoundSettingsCard() {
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
          const Row(
            children: [
              Icon(Icons.volume_up, color: LullabyColors.primary, size: 20),
              SizedBox(width: 8),
              Text(
                'Sound & Notification Alert',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: LullabyColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Sound selection cards (2 columns)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedSound = 'chime'),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _selectedSound == 'chime'
                          ? LullabyColors.primaryFixed.withValues(alpha: 0.45)
                          : LullabyColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedSound == 'chime'
                            ? LullabyColors.primary
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.music_note,
                                color: LullabyColors.primary, size: 18),
                            Icon(
                              _selectedSound == 'chime'
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: LullabyColors.primary,
                              size: 16,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Gentle Chime',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: LullabyColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Calming xylophone lullaby',
                          style: TextStyle(
                            fontSize: 10,
                            color: LullabyColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedSound = 'siren'),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _selectedSound == 'siren'
                          ? LullabyColors.secondaryFixed.withValues(alpha: 0.45)
                          : LullabyColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedSound == 'siren'
                            ? LullabyColors.secondary
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.campaign_outlined,
                                color: LullabyColors.secondary, size: 18),
                            Icon(
                              _selectedSound == 'siren'
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: LullabyColors.secondary,
                              size: 16,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Loud Siren (Urgent)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: LullabyColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Continuous assertive alarm',
                          style: TextStyle(
                            fontSize: 10,
                            color: LullabyColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Emergency Breakthrough Toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: LullabyColors.secondaryFixed.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: LullabyColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.ring_volume,
                      color: Colors.white, size: 17),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency Breakthrough',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: LullabyColors.onSurface,
                        ),
                      ),
                      Text(
                        'Rings parent phone even in Silent or Sleep focus',
                        style: TextStyle(
                          fontSize: 11,
                          color: LullabyColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.scale(
                  scale: 0.85,
                  child: Switch(
                    value: _emergencyBreakthrough,
                    activeTrackColor: LullabyColors.secondary,
                    thumbColor: WidgetStateProperty.all(
                        LullabyColors.surfaceContainerLowest),
                    onChanged: (v) =>
                        setState(() => _emergencyBreakthrough = v),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentEventsCard() {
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
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.history_toggle_off,
                      color: LullabyColors.primary, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Recent Guard Events',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: LullabyColors.onSurface,
                    ),
                  ),
                ],
              ),
              Text(
                'Past 24 Hours',
                style: TextStyle(
                  fontSize: 11,
                  color: LullabyColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Event 1
          _buildGuardLogItem(
            icon: Icons.sync,
            iconBg: LullabyColors.primaryFixed.withValues(alpha: 0.6),
            iconColor: LullabyColors.primary,
            title: 'Rollover Alert',
            time: '03:24 AM',
            detail:
                'Leo moved from back to side. Settled naturally within 12 seconds.',
            status: 'Resolved automatically • Safe posture',
            statusColor: LullabyColors.primary,
          ),
          const SizedBox(height: 10),
          // Event 2
          _buildGuardLogItem(
            icon: Icons.graphic_eq,
            iconBg: LullabyColors.secondaryFixed.withValues(alpha: 0.6),
            iconColor: LullabyColors.secondary,
            title: 'Sound Threshold (68 dB)',
            time: 'Yesterday 23:10 PM',
            detail: 'Mild fussing detected after pacifier dropped.',
            status: 'Sound lasted 18s • White noise auto-resumed',
            statusColor: LullabyColors.secondary,
          ),
        ],
      ),
    );
  }

  Widget _buildGuardLogItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String time,
    required String detail,
    required String status,
    required Color statusColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: LullabyColors.onSurface,
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 11,
                        color: LullabyColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 11,
                    color: LullabyColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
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
          ),
        ],
      ),
    );
  }
}

class _CribBoundaryPainter extends CustomPainter {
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

    // Fill
    final fillPaint = Paint()
      ..color = LullabyColors.primary.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawPath(polyPath, fillPaint);

    // Dashed perimeter
    final strokePaint = Paint()
      ..color = LullabyColors.primary
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    _drawDashedPolygon(canvas, [p1, p2, p3, p4], strokePaint);

    // Corner control anchors
    for (final p in [p1, p2, p3, p4]) {
      canvas.drawCircle(p, 5, Paint()..color = LullabyColors.surface);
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
    final dashLength = 5.0;
    final dashSpace = 4.0;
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
