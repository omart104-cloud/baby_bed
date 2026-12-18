import 'dart:async';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import '../widgets/custom_sparkline.dart';
import '../widgets/responsive_layout.dart';

const String _kLiveCamImageUrl =
    'https://lh3.googleusercontent.com/aida-public/AB6AXuC2GbM_7Hta4lTF_7ADSnOXu_7V2cGBSHHzcKWqN_hmbCOwaxYaQFxk1nJWECHqLaK8jMdYfFocTJV1H9nRD4gw-NHnFxdmQdbRXwNWRycQk4mRh1SYFa-ZtPml4nCPP-29hPWaEoiZw9gIWWG1ZGDxnyZRzNn9ZK4cfMO1WzxWw6vCQdp-a7jSX2WEDwmGXXApX7zHV6cqeNYld3G_997zs6RMq2436Pt7i_UhuXcGEvBpGzFg84Y';

class LiveCamScreen extends StatefulWidget {
  const LiveCamScreen({
    super.key,
    this.onNavigateToAlarms,
    this.nightVisionEnabled = true,
  });

  final VoidCallback? onNavigateToAlarms;
  final bool nightVisionEnabled;

  @override
  State<LiveCamScreen> createState() => LiveCamScreenState();
}

class LiveCamScreenState extends State<LiveCamScreen>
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

  void triggerSnapshot() {
    _snapshotToastTimer?.cancel();
    setState(() => _showSnapshotToast = true);
    _snapshotToastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() => _showSnapshotToast = false);
      }
    });
  }

  void toggleZoom() {
    setState(() {
      _zoomScale = _zoomScale == 1.0 ? 1.75 : 1.0;
    });
  }

  void openFullscreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FullscreenCamScreen(
          initialZoom: _zoomScale,
          onSnapshot: () {
            triggerSnapshot();
            AdaptiveSnackBar.show(
              context,
              message: 'Photo saved to Memory Book',
              type: AdaptiveSnackBarType.success,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScrollBody(
      children: [
        _LiveVideoCard(
          zoomScale: _zoomScale,
          isSpeaking: _isSpeaking,
          showSnapshotToast: _showSnapshotToast,
          nightVisionEnabled: widget.nightVisionEnabled,
          livePulseAnimation: _livePulseAnimation,
          onSpeakChanged: (v) => setState(() => _isSpeaking = v),
          onToggleZoom: toggleZoom,
          onSnapshot: triggerSnapshot,
          onFullscreen: openFullscreen,
        ),
        const SizedBox(height: 16),
        _AmbienceCapsulesBar(
          isLullabyPlaying: _isLullabyPlaying,
          isWhiteNoisePlaying: _isWhiteNoisePlaying,
          isNightlightOn: _isNightlightOn,
          onToggleLullaby: () =>
              setState(() => _isLullabyPlaying = !_isLullabyPlaying),
          onToggleWhiteNoise: () =>
              setState(() => _isWhiteNoisePlaying = !_isWhiteNoisePlaying),
          onToggleNightlight: () =>
              setState(() => _isNightlightOn = !_isNightlightOn),
        ),
        const SizedBox(height: 16),
        const _VitalsSummaryPods(),
        const SizedBox(height: 16),
        const _MicroclimateCard(),
        const SizedBox(height: 16),
        _AlertFootnote(onNavigateToAlarms: widget.onNavigateToAlarms),
      ],
    );
  }
}

/// Fullscreen live camera route using AdaptiveScaffold + AdaptiveAppBar so iOS 26+
/// provides a native Liquid Glass Back button with Hero transition.
class FullscreenCamScreen extends StatefulWidget {
  const FullscreenCamScreen({
    super.key,
    required this.initialZoom,
    required this.onSnapshot,
  });

  final double initialZoom;
  final VoidCallback onSnapshot;

  @override
  State<FullscreenCamScreen> createState() => _FullscreenCamScreenState();
}

class _FullscreenCamScreenState extends State<FullscreenCamScreen> {
  late double _zoom = widget.initialZoom;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AdaptiveScaffold(
      backgroundColor: Colors.black,
      useHeroBackButton: true,
      extendBodyBehindAppBar: true,
      appBar: AdaptiveAppBar(
        title: 'Live Cam • HD',
        useNativeToolbar: true,
        tintColor: colorScheme.primary,
        actions: [
          AdaptiveAppBarAction(
            iosSymbol: _zoom == 1.0
                ? 'plus.magnifyingglass'
                : 'minus.magnifyingglass',
            icon: _zoom == 1.0 ? Icons.zoom_in_rounded : Icons.zoom_out_rounded,
            label: _zoom == 1.0 ? 'Zoom In' : 'Reset Zoom',
            onPressed: () => setState(() => _zoom = _zoom == 1.0 ? 1.75 : 1.0),
          ),
          AdaptiveAppBarAction(
            iosSymbol: 'camera.fill',
            icon: Icons.photo_camera_rounded,
            label: 'Snapshot',
            onPressed: widget.onSnapshot,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: InteractiveViewer(
            minScale: 1.0,
            maxScale: 3.5,
            child: AnimatedScale(
              scale: _zoom,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              child: Image.network(
                _kLiveCamImageUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: colorScheme.inverseSurface,
                  child: const Center(
                    child: Icon(
                      Icons.videocam_off,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveVideoCard extends StatelessWidget {
  const _LiveVideoCard({
    required this.zoomScale,
    required this.isSpeaking,
    required this.showSnapshotToast,
    required this.nightVisionEnabled,
    required this.livePulseAnimation,
    required this.onSpeakChanged,
    required this.onToggleZoom,
    required this.onSnapshot,
    required this.onFullscreen,
  });

  final double zoomScale;
  final bool isSpeaking;
  final bool showSnapshotToast;
  final bool nightVisionEnabled;
  final Animation<double> livePulseAnimation;
  final ValueChanged<bool> onSpeakChanged;
  final VoidCallback onToggleZoom;
  final VoidCallback onSnapshot;
  final VoidCallback onFullscreen;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final viewportHeight = MediaQuery.sizeOf(context).height;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxCardHeight = (viewportHeight * 0.52).clamp(210.0, 440.0);
        final idealHeight = constraints.maxWidth * 0.72;
        final cardHeight = idealHeight.clamp(200.0, maxCardHeight);

        return SizedBox(
          height: cardHeight,
          width: double.infinity,
          child: Container(
            decoration: BoxDecoration(
              color: colorScheme.inverseSurface,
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
                AnimatedScale(
                  scale: zoomScale,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  child: Image.network(
                    _kLiveCamImageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          colors: [
                            colorScheme.onPrimaryContainer,
                            colorScheme.inverseSurface,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.nightlight_round,
                          color: colorScheme.primaryFixedDim,
                          size: 54,
                        ),
                      ),
                    ),
                  ),
                ),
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
                _VideoTopBadges(
                  livePulseAnimation: livePulseAnimation,
                  nightVisionEnabled: nightVisionEnabled,
                ),
                const _VideoVitalsOverlay(),
                _SnapshotToast(visible: showSnapshotToast),
                _VideoBottomControls(
                  isSpeaking: isSpeaking,
                  zoomScale: zoomScale,
                  onSpeakChanged: onSpeakChanged,
                  onToggleZoom: onToggleZoom,
                  onSnapshot: onSnapshot,
                  onFullscreen: onFullscreen,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VideoTopBadges extends StatelessWidget {
  const _VideoTopBadges({
    required this.livePulseAnimation,
    required this.nightVisionEnabled,
  });

  final Animation<double> livePulseAnimation;
  final bool nightVisionEnabled;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Positioned(
      top: 12,
      left: 12,
      right: 12,
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: livePulseAnimation,
                          builder: (context, child) => Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: colorScheme.error.withValues(
                                alpha: livePulseAnimation.value,
                              ),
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
                  if (nightVisionEnabled) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bedtime,
                            color: colorScheme.primaryFixed,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Night Vision',
                            style: TextStyle(
                              color: colorScheme.primaryFixed,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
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
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi, color: colorScheme.primaryFixed, size: 14),
                const SizedBox(width: 4),
                const Text(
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
    );
  }
}

class _VideoVitalsOverlay extends StatelessWidget {
  const _VideoVitalsOverlay();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Positioned(
      top: 48,
      left: 12,
      right: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: colorScheme.primaryFixed.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.device_thermostat,
                  color: colorScheme.primary,
                  size: 14,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'Skin: 36.8°C (Normal)',
                    style: TextStyle(
                      color: colorScheme.onPrimaryFixed,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.airline_seat_flat,
                  color: colorScheme.secondary,
                  size: 14,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'Deep Sleep • 1h 42m',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
    );
  }
}

class _SnapshotToast extends StatelessWidget {
  const _SnapshotToast({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      top: visible ? 84 : 64,
      left: 24,
      right: 24,
      child: IgnorePointer(
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: visible ? 1.0 : 0.0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: colorScheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Photo saved to Memory Book',
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoBottomControls extends StatelessWidget {
  const _VideoBottomControls({
    required this.isSpeaking,
    required this.zoomScale,
    required this.onSpeakChanged,
    required this.onToggleZoom,
    required this.onSnapshot,
    required this.onFullscreen,
  });

  final bool isSpeaking;
  final double zoomScale;
  final ValueChanged<bool> onSpeakChanged;
  final VoidCallback onToggleZoom;
  final VoidCallback onSnapshot;
  final VoidCallback onFullscreen;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Positioned(
      bottom: 12,
      left: 12,
      right: 12,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: GestureDetector(
              onTapDown: (_) => onSpeakChanged(true),
              onTapUp: (_) => onSpeakChanged(false),
              onTapCancel: () => onSpeakChanged(false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: isSpeaking
                      ? colorScheme.secondary
                      : colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSpeaking
                          ? Icons.record_voice_over
                          : Icons.mic_rounded,
                      color: isSpeaking
                          ? colorScheme.onSecondary
                          : colorScheme.onPrimaryContainer,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isSpeaking ? 'Speaking...' : 'Hold to Talk',
                        style: TextStyle(
                          color: isSpeaking
                              ? colorScheme.onSecondary
                              : colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: onToggleZoom,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    child: Text(
                      zoomScale == 1.0 ? '1x' : '2x',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.photo_camera,
                    color: Colors.white,
                    size: 19,
                  ),
                  onPressed: onSnapshot,
                ),
                IconButton(
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.fullscreen,
                    color: Colors.white,
                    size: 21,
                  ),
                  onPressed: onFullscreen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbienceCapsulesBar extends StatelessWidget {
  const _AmbienceCapsulesBar({
    required this.isLullabyPlaying,
    required this.isWhiteNoisePlaying,
    required this.isNightlightOn,
    required this.onToggleLullaby,
    required this.onToggleWhiteNoise,
    required this.onToggleNightlight,
  });

  final bool isLullabyPlaying;
  final bool isWhiteNoisePlaying;
  final bool isNightlightOn;
  final VoidCallback onToggleLullaby;
  final VoidCallback onToggleWhiteNoise;
  final VoidCallback onToggleNightlight;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _AmbiencePill(
              title: 'Brahms Lullaby',
              subtitle: isLullabyPlaying ? 'Playing • Vol 35%' : 'Paused',
              icon: Icons.music_note_rounded,
              isActive: isLullabyPlaying,
              activeColor: colorScheme.primaryFixed,
              activeTextColor: colorScheme.onPrimaryFixed,
              iconColor: colorScheme.primary,
              onTap: onToggleLullaby,
            ),
            const SizedBox(width: 10),
            _AmbiencePill(
              title: 'White Noise',
              subtitle:
                  isWhiteNoisePlaying ? 'Playing • Forest' : 'Rain & Forest',
              icon: Icons.air_rounded,
              isActive: isWhiteNoisePlaying,
              activeColor: colorScheme.primaryFixed,
              activeTextColor: colorScheme.onPrimaryFixed,
              iconColor: colorScheme.primary,
              onTap: onToggleWhiteNoise,
            ),
            const SizedBox(width: 10),
            _AmbiencePill(
              title: 'Nightlight',
              subtitle: isNightlightOn ? 'Warm • 40%' : 'Turned Off',
              icon: Icons.lightbulb_outline_rounded,
              isActive: isNightlightOn,
              activeColor: colorScheme.secondaryFixed,
              activeTextColor: colorScheme.onSecondaryFixed,
              iconColor: colorScheme.secondary,
              onTap: onToggleNightlight,
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbiencePill extends StatelessWidget {
  const _AmbiencePill({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isActive,
    required this.activeColor,
    required this.activeTextColor,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isActive;
  final Color activeColor;
  final Color activeTextColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? activeColor : colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? iconColor : colorScheme.tertiary,
              size: 19,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isActive ? activeTextColor : colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isActive
                        ? activeTextColor.withValues(alpha: 0.8)
                        : colorScheme.onSurfaceVariant,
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
}

class _VitalsSummaryPods extends StatelessWidget {
  const _VitalsSummaryPods();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ResponsiveColumns(
      minItemWidth: 105,
      maxColumns: 3,
      spacing: 10,
      runSpacing: 10,
      children: [
        _MetricPod(
          label: 'Respiration',
          value: '34',
          unit: 'bpm',
          status: 'Regular rhythm',
          topWidget: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          sparkline: CustomPaint(
            size: const Size(double.infinity, 16),
            painter: RespirationWavePainter(
              color: colorScheme.primary.withValues(alpha: 0.45),
            ),
          ),
        ),
        _MetricPod(
          label: 'Heart Rate',
          value: '115',
          unit: 'bpm',
          status: 'Calm resting',
          topWidget: Icon(
            Icons.favorite,
            color: colorScheme.secondary,
            size: 14,
          ),
          sparkline: CustomPaint(
            size: const Size(double.infinity, 16),
            painter: EcgSparklinePainter(
              color: colorScheme.secondary.withValues(alpha: 0.45),
            ),
          ),
        ),
        _MetricPod(
          label: 'Motion',
          value: '0.2',
          unit: 'idx',
          status: 'Still asleep',
          topWidget: Icon(Icons.waves, color: colorScheme.primary, size: 14),
          sparkline: CustomPaint(
            size: const Size(double.infinity, 16),
            painter: MotionFlatlinePainter(
              color: colorScheme.primary.withValues(alpha: 0.45),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricPod extends StatelessWidget {
  const _MetricPod({
    required this.label,
    required this.value,
    required this.unit,
    required this.status,
    required this.topWidget,
    required this.sparkline,
  });

  final String label;
  final String value;
  final String unit;
  final String status;
  final Widget topWidget;
  final Widget sparkline;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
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
                  style: TextStyle(
                    color: colorScheme.tertiary,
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
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: TextStyle(fontSize: 11, color: colorScheme.tertiary),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            status,
            style: TextStyle(
              fontSize: 11,
              color: colorScheme.primary,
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
}

class _MicroclimateCard extends StatelessWidget {
  const _MicroclimateCard();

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
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryFixed.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.thermostat,
                        color: colorScheme.primary,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Crib Microclimate',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Comfort: 20.0°C – 22.2°C',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.tertiary,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryFixed.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Optimal',
                  style: TextStyle(
                    color: colorScheme.onPrimaryFixed,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '18°C Cool',
                  style: TextStyle(color: colorScheme.tertiary, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Flexible(
                child: Text(
                  'Current: 21.5°C',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Flexible(
                child: Text(
                  '25°C Warm',
                  style: TextStyle(color: colorScheme.tertiary, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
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
                        color: colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    Positioned(
                      left: w * 0.28,
                      width: w * 0.32,
                      top: 1,
                      bottom: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colorScheme.primaryFixed,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    Positioned(
                      left: w > 10 ? (w * 0.50 - 5).clamp(0.0, w - 10) : 0.0,
                      top: 1,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          ResponsiveColumns(
            minItemWidth: 150,
            maxColumns: 2,
            spacing: 10,
            runSpacing: 10,
            children: [
              _SubMetricTile(
                icon: Icons.eco_rounded,
                label: 'Air Quality',
                value: '98% Clean (Good)',
              ),
              _SubMetricTile(
                icon: Icons.water_drop_outlined,
                label: 'Humidity',
                value: '52% Balanced',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubMetricTile extends StatelessWidget {
  const _SubMetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: colorScheme.tertiary, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertFootnote extends StatelessWidget {
  const _AlertFootnote({this.onNavigateToAlarms});

  final VoidCallback? onNavigateToAlarms;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.notifications_paused,
            color: colorScheme.primary,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Crying and rollover smart notifications are active for this camera stream.',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onNavigateToAlarms,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Settings',
              style: TextStyle(
                color: colorScheme.primary,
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
