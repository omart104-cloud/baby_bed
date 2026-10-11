import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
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
        return AdaptiveToolbarHost(
          child: MediaQuery(
            data: mq.copyWith(
              textScaler: mq.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.25),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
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

    return AdaptiveScaffold(
      backgroundColor: LullabyColors.surface,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            const AppHeader(),
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: screens,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdaptiveBottomNavigationBar(
        selectedIndex: _currentIndex,
        onTap: _onTabSelected,
        selectedItemColor: LullabyColors.primary,
        unselectedItemColor: LullabyColors.onSurfaceVariant,
        useNativeBottomBar: true,
        items: [
          AdaptiveNavigationDestination(
            icon: PlatformInfo.isIOS26OrHigher()
                ? 'video'
                : Icons.videocam_outlined,
            selectedIcon: PlatformInfo.isIOS26OrHigher()
                ? 'video.fill'
                : Icons.videocam_rounded,
            label: 'Live Cam',
          ),
          AdaptiveNavigationDestination(
            icon: PlatformInfo.isIOS26OrHigher()
                ? 'thermometer.medium'
                : Icons.thermostat_outlined,
            selectedIcon: PlatformInfo.isIOS26OrHigher()
                ? 'thermometer.medium'
                : Icons.thermostat_rounded,
            label: 'Vitals',
          ),
          AdaptiveNavigationDestination(
            icon: PlatformInfo.isIOS26OrHigher()
                ? 'clock.arrow.circlepath'
                : Icons.history_rounded,
            selectedIcon: PlatformInfo.isIOS26OrHigher()
                ? 'clock.fill'
                : Icons.history_rounded,
            label: 'Timeline',
          ),
          AdaptiveNavigationDestination(
            icon: PlatformInfo.isIOS26OrHigher()
                ? 'bell.badge'
                : Icons.notifications_active_outlined,
            selectedIcon: PlatformInfo.isIOS26OrHigher()
                ? 'bell.badge.fill'
                : Icons.notifications_active_rounded,
            label: 'Motion Alarm',
          ),
        ],
        cupertinoTabBar: CupertinoTabBar(
          currentIndex: _currentIndex,
          onTap: _onTabSelected,
          activeColor: LullabyColors.primary,
          inactiveColor: LullabyColors.onSurfaceVariant,
          backgroundColor: LullabyColors.surface.withValues(alpha: 0.95),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.videocam_outlined),
              activeIcon: Icon(Icons.videocam_rounded),
              label: 'Live Cam',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.thermostat_outlined),
              activeIcon: Icon(Icons.thermostat_rounded),
              label: 'Vitals',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              activeIcon: Icon(Icons.history_rounded),
              label: 'Timeline',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_active_outlined),
              activeIcon: Icon(Icons.notifications_active_rounded),
              label: 'Motion Alarm',
            ),
          ],
        ),
      ),
    );
  }
}
