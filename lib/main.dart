import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'widgets/app_header.dart';
import 'screens/live_cam_screen.dart';
import 'screens/vitals_screen.dart';
import 'screens/timeline_screen.dart';
import 'screens/motion_alarm_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: LullabyColors.surface,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const LullabyCareApp());
}

class LullabyCareApp extends StatelessWidget {
  const LullabyCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LullabyCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.25),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      LiveCamScreen(
        onNavigateToAlarms: () => _onTabSelected(3),
      ),
      const VitalsScreen(),
      const TimelineScreen(),
      const MotionAlarmScreen(),
    ];

    return Scaffold(
      backgroundColor: LullabyColors.surface,
      appBar: const AppHeader(),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(
        top: 6,
        bottom: bottomPadding > 0 ? bottomPadding : 8,
        left: 4,
        right: 4,
      ),
      decoration: BoxDecoration(
        color: LullabyColors.surface.withValues(alpha: 0.95),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2A3633).withValues(alpha: 0.07),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildNavItem(
              index: 0,
              icon: Icons.videocam_outlined,
              activeIcon: Icons.videocam_rounded,
              label: 'Live Cam',
            ),
          ),
          Expanded(
            child: _buildNavItem(
              index: 1,
              icon: Icons.thermostat_outlined,
              activeIcon: Icons.thermostat_rounded,
              label: 'Vitals',
            ),
          ),
          Expanded(
            child: _buildNavItem(
              index: 2,
              icon: Icons.history_rounded,
              activeIcon: Icons.history_rounded,
              label: 'Timeline',
            ),
          ),
          Expanded(
            child: _buildNavItem(
              index: 3,
              icon: Icons.notifications_active_outlined,
              activeIcon: Icons.notifications_active_rounded,
              label: 'Motion Alarm',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;

    return InkWell(
      onTap: () => _onTabSelected(index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? LullabyColors.primaryFixed.withValues(alpha: 0.5)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 22,
              color: isSelected
                  ? LullabyColors.primary
                  : LullabyColors.onSurfaceVariant,
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? LullabyColors.primary
                      : LullabyColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
