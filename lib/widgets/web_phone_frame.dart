import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Wraps the app in a realistic iPhone preview frame on desktop web browsers
/// so shared web links present the app in true mobile phone proportions.
/// On native iOS/Android and narrow mobile web browsers, renders [child] directly.
class WebPhoneFrame extends StatelessWidget {
  const WebPhoneFrame({super.key, required this.child});

  final Widget child;

  static const Size _phoneScreenSize = Size(393, 852);
  static const double _bezelPadding = 12;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 520) {
          return child;
        }

        final mq = MediaQuery.of(context);
        final phoneMq = mq.copyWith(
          size: _phoneScreenSize,
          padding: const EdgeInsets.only(top: 12, bottom: 16),
          viewPadding: const EdgeInsets.only(top: 12, bottom: 16),
        );

        return Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.2),
              radius: 1.1,
              colors: [Color(0xFFF3F5F2), Color(0xFFDDE3DE)],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: _PhoneBezel(
                          screenSize: _phoneScreenSize,
                          bezelPadding: _bezelPadding,
                          child: MediaQuery(
                            data: phoneMq,
                            child: child,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'LullabyCare • Interactive Mobile Preview',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF424845),
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PhoneBezel extends StatelessWidget {
  const _PhoneBezel({
    required this.screenSize,
    required this.bezelPadding,
    required this.child,
  });

  final Size screenSize;
  final double bezelPadding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenSize.width + bezelPadding * 2,
      height: screenSize.height + bezelPadding * 2 + 34,
      padding: EdgeInsets.all(bezelPadding),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C1B),
        borderRadius: BorderRadius.circular(52),
        border: Border.all(color: const Color(0xFF4A4E4C), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: Container(
          color: const Color(0xFFFAF9F6),
          child: Column(
            children: [
              const _MockStatusBar(),
              Expanded(child: child),
              const _MockHomeIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MockStatusBar extends StatelessWidget {
  const _MockStatusBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      color: const Color(0xFFFAF9F6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '9:41',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1C1A),
              decoration: TextDecoration.none,
            ),
          ),
          Container(
            width: 96,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF111211),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.signal_cellular_4_bar, size: 13, color: Color(0xFF1A1C1A)),
              SizedBox(width: 4),
              Icon(Icons.wifi, size: 13, color: Color(0xFF1A1C1A)),
              SizedBox(width: 4),
              Icon(Icons.battery_full, size: 15, color: Color(0xFF1A1C1A)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MockHomeIndicator extends StatelessWidget {
  const _MockHomeIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 18,
      color: const Color(0xFFFAF9F6),
      alignment: Alignment.center,
      child: Container(
        width: 120,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1C1A).withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
