import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_sparkline.dart';

class LiveCamScreen extends StatefulWidget {
  final VoidCallback? onNavigateToAlarms;

  const LiveCamScreen({super.key, this.onNavigateToAlarms});

  @override
  State<LiveCamScreen> createState() => _LiveCamScreenState();
}

class _LiveCamScreenState extends State<LiveCamScreen>
    with SingleTickerProviderStateMixin {
  bool _isSpeaking = false;
  double _zoomScale = 1.0;
  bool _showSnapshotToast = false;
  Timer? _snapshotToastTimer;

  bool _isLullabyPlaying = true;
  bool _isWhiteNoisePlaying = false;
  bool _isNightlightOn = true;

  late AnimationController _livePulseController;
  late Animation<double> _livePulseAnimation;

  @override
  void initState() {
    super.initState();
    _livePulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _livePulseAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _livePulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _snapshotToastTimer?.cancel();
    _livePulseController.dispose();
    super.dispose();
  }

  void _triggerSnapshot() {
    _snapshotToastTimer?.cancel();
    setState(() {
      _showSnapshotToast = true;
    });
    _snapshotToastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() {
          _showSnapshotToast = false;
        });
      }
    });
  }

  void _toggleZoom() {
    setState(() {
      _zoomScale = _zoomScale == 1.0 ? 1.75 : 1.0;
    });
  }

  void _openFullscreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: Image.network(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuC2GbM_7Hta4lTF_7ADSnOXu_7V2cGBSHHzcKWqN_hmbCOwaxYaQFxk1nJWECHqLaK8jMdYfFocTJV1H9nRD4gw-NHnFxdmQdbRXwNWRycQk4mRh1SYFa-ZtPml4nCPP-29hPWaEoiZw9gIWWG1ZGDxnyZRzNn9ZK4cfMO1WzxWw6vCQdp-a7jSX2WEDwmGXXApX7zHV6cqeNYld3G_997zs6RMq2436Pt7i_UhuXcGEvBpGzFg84Y',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: LullabyColors.inverseSurface,
                      child: const Center(
                        child: Icon(Icons.videocam_off, color: Colors.white, size: 64),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 48,
                left: 16,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Live Cam Feed Card
        _buildLiveVideoCard(context),
        const SizedBox(height: 16),

        // Nursery Ambience & Sound Control Capsule Bar
        _buildAmbienceCapsules(),
        const SizedBox(height: 16),

        // Real-Time Vitals Summary Pods (3 Columns)
        _buildVitalsPods(),
        const SizedBox(height: 16),

        // Crib Environmental Health Bento Card
        _buildMicroclimateCard(),
        const SizedBox(height: 16),

        // Activity Alert Footnote
        _buildAlertFootnote(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildLiveVideoCard(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          color: LullabyColors.inverseSurface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video Feed Image with Zoom Animation
            AnimatedScale(
              scale: _zoomScale,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              child: Image.network(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuC2GbM_7Hta4lTF_7ADSnOXu_7V2cGBSHHzcKWqN_hmbCOwaxYaQFxk1nJWECHqLaK8jMdYfFocTJV1H9nRD4gw-NHnFxdmQdbRXwNWRycQk4mRh1SYFa-ZtPml4nCPP-29hPWaEoiZw9gIWWG1ZGDxnyZRzNn9ZK4cfMO1WzxWw6vCQdp-a7jSX2WEDwmGXXApX7zHV6cqeNYld3G_997zs6RMq2436Pt7i_UhuXcGEvBpGzFg84Y',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      colors: [Color(0xFF38433E), Color(0xFF1E2421)],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.nightlight_round,
                      color: LullabyColors.primaryFixedDim,
                      size: 54,
                    ),
                  ),
                ),
              ),
            ),

            // Vignette & gradient scrims
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.75),
                  ],
                  stops: const [0.0, 0.28, 0.70, 1.0],
                ),
              ),
            ),

            // Top Floating Meta Badges
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // LIVE red pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              AnimatedBuilder(
                                animation: _livePulseAnimation,
                                builder: (context, child) => Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: LullabyColors.error
                                        .withValues(alpha: _livePulseAnimation.value),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              const Text(
                                'LIVE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Night Vision
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.bedtime,
                                  color: LullabyColors.primaryFixed, size: 13),
                              SizedBox(width: 4),
                              Text(
                                'Night Vision',
                                style: TextStyle(
                                  color: LullabyColors.primaryFixed,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        // 1080p HD
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '1080p HD',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    // Signal
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.wifi,
                              color: LullabyColors.primaryFixed, size: 14),
                          SizedBox(width: 4),
                          Text(
                            '5G',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Middle Floating Vitals Overlay
            Positioned(
              top: 52,
              left: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: LullabyColors.primaryFixed.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.device_thermostat,
                            color: LullabyColors.primary, size: 14),
                        SizedBox(width: 5),
                        Text(
                          'Skin: 36.8°C ',
                          style: TextStyle(
                            color: LullabyColors.onPrimaryFixed,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          '(Normal)',
                          style: TextStyle(
                            color: LullabyColors.onPrimaryFixedVariant,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.airline_seat_flat,
                            color: LullabyColors.secondary, size: 14),
                        SizedBox(width: 5),
                        Text(
                          'Deep Sleep • 1h 42m',
                          style: TextStyle(
                            color: LullabyColors.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.home_outlined, color: Colors.white, size: 13),
                        SizedBox(width: 5),
                        Text(
                          '21.5°C • 52% RH',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Center Snapshot Toast Alert
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              top: _showSnapshotToast ? 90 : 70,
              left: 32,
              right: 32,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: _showSnapshotToast ? 1.0 : 0.0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle,
                            color: LullabyColors.primary, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Photo saved to Memory Book',
                          style: TextStyle(
                            color: LullabyColors.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Controls Overlay
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: math.max(0.0, MediaQuery.of(context).size.width - 56),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Talk to baby (Push to talk)
                      GestureDetector(
                        onTapDown: (_) => setState(() => _isSpeaking = true),
                        onTapUp: (_) => setState(() => _isSpeaking = false),
                        onTapCancel: () => setState(() => _isSpeaking = false),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: _isSpeaking
                                ? LullabyColors.secondary
                                : LullabyColors.primaryContainer,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isSpeaking
                                    ? Icons.record_voice_over
                                    : Icons.mic_rounded,
                                color: _isSpeaking
                                    ? LullabyColors.onSecondary
                                    : LullabyColors.onPrimaryContainer,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _isSpeaking ? 'Speaking...' : 'Hold to Talk',
                                style: TextStyle(
                                  color: _isSpeaking
                                      ? LullabyColors.onSecondary
                                      : LullabyColors.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Video utility icons
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          children: [
                            // Zoom Toggle
                            InkWell(
                              onTap: _toggleZoom,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 6),
                                child: Text(
                                  _zoomScale == 1.0 ? '1x' : '2x',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            // Quick Snapshot
                            IconButton(
                              padding: const EdgeInsets.all(6),
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.photo_camera,
                                  color: Colors.white, size: 19),
                              onPressed: _triggerSnapshot,
                            ),
                            // Fullscreen
                            IconButton(
                              padding: const EdgeInsets.all(6),
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.fullscreen,
                                  color: Colors.white, size: 21),
                              onPressed: () => _openFullscreen(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmbienceCapsules() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2A3633).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Lullaby
            _buildAmbiencePill(
              title: 'Brahms Lullaby',
              subtitle: _isLullabyPlaying ? 'Playing • Vol 35%' : 'Paused',
              icon: Icons.music_note_rounded,
              isActive: _isLullabyPlaying,
              activeColor: LullabyColors.primaryFixed,
              activeTextColor: LullabyColors.onPrimaryFixed,
              iconColor: LullabyColors.primary,
              onTap: () =>
                  setState(() => _isLullabyPlaying = !_isLullabyPlaying),
            ),
            const SizedBox(width: 10),
            // White Noise
            _buildAmbiencePill(
              title: 'White Noise',
              subtitle: _isWhiteNoisePlaying ? 'Playing • Forest' : 'Rain & Forest',
              icon: Icons.air_rounded,
              isActive: _isWhiteNoisePlaying,
              activeColor: LullabyColors.primaryFixed,
              activeTextColor: LullabyColors.onPrimaryFixed,
              iconColor: LullabyColors.primary,
              onTap: () => setState(
                  () => _isWhiteNoisePlaying = !_isWhiteNoisePlaying),
            ),
            const SizedBox(width: 10),
            // Nightlight
            _buildAmbiencePill(
              title: 'Nightlight',
              subtitle: _isNightlightOn ? 'Warm • 40%' : 'Turned Off',
              icon: Icons.lightbulb_outline_rounded,
              isActive: _isNightlightOn,
              activeColor: LullabyColors.secondaryFixed,
              activeTextColor: LullabyColors.onSecondaryFixed,
              iconColor: LullabyColors.secondary,
              onTap: () =>
                  setState(() => _isNightlightOn = !_isNightlightOn),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmbiencePill({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isActive,
    required Color activeColor,
    required Color activeTextColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? activeColor : LullabyColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? iconColor : LullabyColors.tertiary, size: 19),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isActive ? activeTextColor : LullabyColors.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isActive
                        ? activeTextColor.withValues(alpha: 0.8)
                        : LullabyColors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalsPods() {
    return Row(
      children: [
        // Respiration
        Expanded(
          child: _buildMetricPod(
            label: 'Respiration',
            value: '34',
            unit: 'bpm',
            status: 'Regular rhythm',
            topWidget: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: LullabyColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            sparkline: CustomPaint(
              size: const Size(double.infinity, 16),
              painter: RespirationWavePainter(
                  color: LullabyColors.primary.withValues(alpha: 0.45)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Heart Rate
        Expanded(
          child: _buildMetricPod(
            label: 'Heart Rate',
            value: '115',
            unit: 'bpm',
            status: 'Calm resting',
            topWidget: const Icon(
              Icons.favorite,
              color: LullabyColors.secondary,
              size: 14,
            ),
            sparkline: CustomPaint(
              size: const Size(double.infinity, 16),
              painter: EcgSparklinePainter(
                  color: LullabyColors.secondary.withValues(alpha: 0.45)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Motion
        Expanded(
          child: _buildMetricPod(
            label: 'Motion',
            value: '0.2',
            unit: 'idx',
            status: 'Still asleep',
            topWidget: const Icon(
              Icons.waves,
              color: LullabyColors.primary,
              size: 14,
            ),
            sparkline: CustomPaint(
              size: const Size(double.infinity, 16),
              painter: MotionFlatlinePainter(
                  color: LullabyColors.primary.withValues(alpha: 0.45)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricPod({
    required String label,
    required String value,
    required String unit,
    required String status,
    required Widget topWidget,
    required Widget sparkline,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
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
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: LullabyColors.tertiary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              topWidget,
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: LullabyColors.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 11,
                  color: LullabyColors.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            status,
            style: const TextStyle(
              fontSize: 11,
              color: LullabyColors.primary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          sparkline,
        ],
      ),
    );
  }

  Widget _buildMicroclimateCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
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
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: LullabyColors.primaryFixed.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.thermostat,
                        color: LullabyColors.primary,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Crib Microclimate',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: LullabyColors.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Comfort: 20.0°C – 22.2°C',
                            style: TextStyle(
                              fontSize: 12,
                              color: LullabyColors.tertiary,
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LullabyColors.primaryFixed.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Optimal',
                  style: TextStyle(
                    color: LullabyColors.onPrimaryFixed,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Temperature range indicator bar
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('18°C Cool',
                  style: TextStyle(color: LullabyColors.tertiary, fontSize: 11)),
              Text('Current: 21.5°C',
                  style: TextStyle(
                      color: LullabyColors.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
              Text('25°C Warm',
                  style: TextStyle(color: LullabyColors.tertiary, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              return SizedBox(
                height: 12,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: LullabyColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    // Sweet-spot zone band
                    Positioned(
                      left: w * 0.28,
                      width: w * 0.32,
                      top: 1,
                      bottom: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: LullabyColors.primaryFixed,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    // Active needle pin
                    Positioned(
                      left: w > 10 ? (w * 0.50 - 5).clamp(0.0, w - 10) : 0.0,
                      top: 1,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: LullabyColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // Sub-metrics Grid
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: LullabyColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.eco_rounded,
                          color: LullabyColors.primary, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Air Quality',
                                style: TextStyle(
                                    color: LullabyColors.tertiary, fontSize: 11)),
                            Text('98% Clean (Good)',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: LullabyColors.onSurface)),
                          ],
                        ),
                      ),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: LullabyColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: LullabyColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.water_drop_outlined,
                          color: LullabyColors.primary, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Humidity',
                                style: TextStyle(
                                    color: LullabyColors.tertiary, fontSize: 11)),
                            Text('52% Balanced',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: LullabyColors.onSurface)),
                          ],
                        ),
                      ),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: LullabyColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlertFootnote() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: LullabyColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_paused,
              color: LullabyColors.primary, size: 22),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Crying and rollover smart notifications are active for this camera stream.',
              style: TextStyle(
                color: LullabyColors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: widget.onNavigateToAlarms,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Settings',
              style: TextStyle(
                color: LullabyColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
