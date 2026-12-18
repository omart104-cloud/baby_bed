import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/live_cam_screen.dart';
import 'screens/motion_alarm_screen.dart';
import 'screens/profile_settings_screen.dart';
import 'screens/timeline_screen.dart';
import 'screens/vitals_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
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
    return AdaptiveApp(
      title: 'LullabyCare',
      // Force light mode across Material, Cupertino, and iOS 26 Liquid Glass
      // platform views so native bars never render dark over the light UI.
      themeMode: ThemeMode.light,
      materialLightTheme: AppTheme.theme,
      cupertinoLightTheme: AppTheme.cupertinoTheme,
      material: (context, platform) =>
          const MaterialAppData(debugShowCheckedModeBanner: false),
      cupertino: (context, platform) =>
          const CupertinoAppData(debugShowCheckedModeBanner: false),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            platformBrightness: Brightness.light,
            textScaler: mq.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.25,
            ),
          ),
          child: Theme(
            data: AppTheme.theme,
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

  // Per-tab navigation & sort/filter state driven by AdaptiveAppBar actions
  bool _nightVisionEnabled = true;
  VitalsSortOrder _vitalsSort = VitalsSortOrder.newest;
  TimelineSortOrder _timelineSort = TimelineSortOrder.newest;
  String _timelineFilter = 'all';
  AlarmLogSortOrder _alarmSort = AlarmLogSortOrder.newest;
  int _activeShieldsCount = 4;

  final GlobalKey<LiveCamScreenState> _liveCamKey = GlobalKey();
  final GlobalKey<VitalsScreenState> _vitalsKey = GlobalKey();
  final GlobalKey<TimelineScreenState> _timelineKey = GlobalKey();
  final GlobalKey<MotionAlarmScreenState> _alarmKey = GlobalKey();

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
    }
  }

  void _openProfileSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ProfileSettingsScreen(),
      ),
    );
  }

  AdaptiveAppBar _buildAppBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final profileAction = AdaptiveAppBarAction(
      iosSymbol: 'person.crop.circle',
      icon: Icons.account_circle_outlined,
      label: 'Profile',
      onPressed: _openProfileSettings,
    );

    switch (_currentIndex) {
      case 0:
        return AdaptiveAppBar(
          title: 'LullabyCare',
          subtitle: 'Baby Leo • Sleeping soundly',
          useNativeToolbar: true,
          tintColor: colorScheme.primary,
          actions: [
            AdaptiveAppBarAction(
              iosSymbol: 'ellipsis.circle',
              icon: Icons.tune_rounded,
              label: 'Camera Controls',
              menuItems: [
                const AdaptivePopupMenuDivider(title: 'Live Camera'),
                AdaptivePopupMenuItem<String>(
                  label: _nightVisionEnabled
                      ? 'Night Vision: On'
                      : 'Night Vision: Off',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'moon.stars.fill'
                      : Icons.bedtime_rounded,
                  selected: _nightVisionEnabled,
                  value: 'night_vision',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Take Snapshot',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'camera.fill'
                      : Icons.photo_camera_rounded,
                  value: 'snapshot',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Toggle Zoom',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'plus.magnifyingglass'
                      : Icons.zoom_in_rounded,
                  value: 'zoom',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Fullscreen Feed',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'arrow.up.left.and.arrow.down.right'
                      : Icons.fullscreen_rounded,
                  value: 'fullscreen',
                ),
              ],
              onMenuItemSelected: (_, item) {
                switch (item.value) {
                  case 'night_vision':
                    setState(() => _nightVisionEnabled = !_nightVisionEnabled);
                  case 'snapshot':
                    _liveCamKey.currentState?.triggerSnapshot();
                  case 'zoom':
                    _liveCamKey.currentState?.toggleZoom();
                  case 'fullscreen':
                    _liveCamKey.currentState?.openFullscreen();
                }
              },
            ),
            profileAction,
          ],
        );

      case 1:
        return AdaptiveAppBar(
          title: 'Vitals',
          subtitle: 'Core Temp 36.9°C • Optimal',
          useNativeToolbar: true,
          tintColor: colorScheme.primary,
          actions: [
            AdaptiveAppBarAction(
              iosSymbol: 'arrow.up.arrow.down',
              icon: Icons.sort_rounded,
              label: 'Sort Vitals',
              menuItems: [
                const AdaptivePopupMenuDivider(title: 'Sort Readouts'),
                AdaptivePopupMenuItem<String>(
                  label: 'Newest First',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'clock.arrow.circlepath'
                      : Icons.schedule_rounded,
                  selected: _vitalsSort == VitalsSortOrder.newest,
                  value: 'newest',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Oldest First',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'clock'
                      : Icons.history_rounded,
                  selected: _vitalsSort == VitalsSortOrder.oldest,
                  value: 'oldest',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Highest Temp',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'thermometer.high'
                      : Icons.arrow_upward_rounded,
                  selected: _vitalsSort == VitalsSortOrder.highestTemp,
                  value: 'high',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Lowest Temp',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'thermometer.low'
                      : Icons.arrow_downward_rounded,
                  selected: _vitalsSort == VitalsSortOrder.lowestTemp,
                  value: 'low',
                ),
                const AdaptivePopupMenuDivider(title: 'Reference'),
                AdaptivePopupMenuItem<String>(
                  label: 'AAP TOG Guide',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'tshirt.fill'
                      : Icons.checkroom_rounded,
                  value: 'tog',
                ),
              ],
              onMenuItemSelected: (_, item) {
                switch (item.value) {
                  case 'newest':
                    setState(() => _vitalsSort = VitalsSortOrder.newest);
                  case 'oldest':
                    setState(() => _vitalsSort = VitalsSortOrder.oldest);
                  case 'high':
                    setState(() => _vitalsSort = VitalsSortOrder.highestTemp);
                  case 'low':
                    setState(() => _vitalsSort = VitalsSortOrder.lowestTemp);
                  case 'tog':
                    _vitalsKey.currentState?.showTogChartDialog();
                }
              },
            ),
            profileAction,
          ],
        );

      case 2:
        return AdaptiveAppBar(
          title: 'Timeline',
          subtitle: 'Baby Leo\'s Day',
          useNativeToolbar: true,
          tintColor: colorScheme.primary,
          actions: [
            AdaptiveAppBarAction(
              iosSymbol: 'arrow.up.arrow.down',
              icon: Icons.sort_rounded,
              label: 'Sort & Filter',
              menuItems: [
                const AdaptivePopupMenuDivider(title: 'Sort Order'),
                AdaptivePopupMenuItem<String>(
                  label: 'Newest First',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'arrow.down'
                      : Icons.arrow_downward_rounded,
                  selected: _timelineSort == TimelineSortOrder.newest,
                  value: 'sort_newest',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Oldest First',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'arrow.up'
                      : Icons.arrow_upward_rounded,
                  selected: _timelineSort == TimelineSortOrder.oldest,
                  value: 'sort_oldest',
                ),
                const AdaptivePopupMenuDivider(title: 'Filter Events'),
                AdaptivePopupMenuItem<String>(
                  label: 'All Events',
                  selected: _timelineFilter == 'all',
                  value: 'filter_all',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Motion Only',
                  selected: _timelineFilter == 'motion',
                  value: 'filter_motion',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Crying & Sounds',
                  selected: _timelineFilter == 'sound',
                  value: 'filter_sound',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Temp & Routine',
                  selected: _timelineFilter == 'temp',
                  value: 'filter_temp',
                ),
              ],
              onMenuItemSelected: (_, item) {
                switch (item.value) {
                  case 'sort_newest':
                    setState(() => _timelineSort = TimelineSortOrder.newest);
                  case 'sort_oldest':
                    setState(() => _timelineSort = TimelineSortOrder.oldest);
                  case 'filter_all':
                    setState(() => _timelineFilter = 'all');
                  case 'filter_motion':
                    setState(() => _timelineFilter = 'motion');
                  case 'filter_sound':
                    setState(() => _timelineFilter = 'sound');
                  case 'filter_temp':
                    setState(() => _timelineFilter = 'temp');
                }
              },
            ),
            AdaptiveAppBarAction(
              iosSymbol: 'calendar',
              icon: Icons.calendar_month_rounded,
              label: 'Calendar',
              onPressed: () => _timelineKey.currentState?.openCalendarPicker(),
            ),
            profileAction,
          ],
        );

      default:
        return AdaptiveAppBar(
          title: 'Motion Alarm',
          subtitle: 'Crib Security • $_activeShieldsCount Active',
          useNativeToolbar: true,
          tintColor: colorScheme.primary,
          actions: [
            AdaptiveAppBarAction(
              iosSymbol: 'arrow.up.arrow.down',
              icon: Icons.sort_rounded,
              label: 'Sort Events',
              menuItems: [
                const AdaptivePopupMenuDivider(title: 'Sort Guard Logs'),
                AdaptivePopupMenuItem<String>(
                  label: 'Newest First',
                  selected: _alarmSort == AlarmLogSortOrder.newest,
                  value: 'newest',
                ),
                AdaptivePopupMenuItem<String>(
                  label: 'Highest Priority First',
                  selected: _alarmSort == AlarmLogSortOrder.priority,
                  value: 'priority',
                ),
                const AdaptivePopupMenuDivider(title: 'Actions'),
                AdaptivePopupMenuItem<String>(
                  label: 'Reset Recommended Defaults',
                  icon: PlatformInfo.isIOS26OrHigher()
                      ? 'arrow.counterclockwise'
                      : Icons.restore_rounded,
                  value: 'reset',
                ),
              ],
              onMenuItemSelected: (_, item) {
                switch (item.value) {
                  case 'newest':
                    setState(() => _alarmSort = AlarmLogSortOrder.newest);
                  case 'priority':
                    setState(() => _alarmSort = AlarmLogSortOrder.priority);
                  case 'reset':
                    _alarmKey.currentState?.resetDefaults();
                }
              },
            ),
            profileAction,
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screens = [
      LiveCamScreen(
        key: _liveCamKey,
        nightVisionEnabled: _nightVisionEnabled,
        onNavigateToAlarms: () => _onTabSelected(3),
      ),
      VitalsScreen(
        key: _vitalsKey,
        sortOrder: _vitalsSort,
      ),
      TimelineScreen(
        key: _timelineKey,
        sortOrder: _timelineSort,
        activeFilter: _timelineFilter,
        onFilterChanged: (f) => setState(() => _timelineFilter = f),
      ),
      MotionAlarmScreen(
        key: _alarmKey,
        sortOrder: _alarmSort,
        onActiveShieldsChanged: (c) => setState(() => _activeShieldsCount = c),
      ),
    ];

    return AdaptiveScaffold(
      backgroundColor: colorScheme.surface,
      appBar: _buildAppBar(context),
      useFixedToolbar: true,
      useHeroBackButton: true,
      enableBlur: true,
      minimizeBehavior: TabBarMinimizeBehavior.onScrollDown,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: AdaptiveBottomNavigationBar(
        selectedIndex: _currentIndex,
        onTap: _onTabSelected,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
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
            badgeCount: _activeShieldsCount > 0 ? _activeShieldsCount : null,
            badgeColor: colorScheme.primary,
            badgeTextColor: colorScheme.onPrimary,
          ),
        ],
        cupertinoTabBar: CupertinoTabBar(
          currentIndex: _currentIndex,
          onTap: _onTabSelected,
          activeColor: colorScheme.primary,
          inactiveColor: colorScheme.onSurfaceVariant,
          backgroundColor: colorScheme.surface.withValues(alpha: 0.94),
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
