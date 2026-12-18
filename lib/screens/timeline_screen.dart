import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import '../widgets/responsive_layout.dart';

enum TimelineSortOrder { newest, oldest }

class _TimelineEvent {
  const _TimelineEvent({
    required this.id,
    required this.sortOrderWeight,
    required this.category,
    required this.time,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.trailingLabel,
    required this.icon,
    this.hasVideoClip = false,
    this.tags = const [],
  });

  final String id;
  final int sortOrderWeight;
  final String category; // 'motion', 'sound', 'temp'
  final String time;
  final String badge;
  final String title;
  final String subtitle;
  final String trailingLabel;
  final IconData icon;
  final bool hasVideoClip;
  final List<String> tags;
}

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({
    super.key,
    this.sortOrder = TimelineSortOrder.newest,
    this.activeFilter = 'all',
    this.onFilterChanged,
  });

  final TimelineSortOrder sortOrder;
  final String activeFilter;
  final ValueChanged<String>? onFilterChanged;

  @override
  State<TimelineScreen> createState() => TimelineScreenState();
}

class TimelineScreenState extends State<TimelineScreen> {
  int _selectedDayIndex = 2;
  double _scrubPercent = 14.2;
  bool _isPlaying = false;

  static const List<String> _days = ['Oct 22', 'Yesterday', 'Today'];
  static const List<String> _dayFullNames = [
    'Tue, Oct 22',
    'Yesterday, Oct 23',
    'Today, Oct 24',
  ];

  static const List<_TimelineEvent> _allEvents = [
    _TimelineEvent(
      id: 'motion_1',
      sortOrderWeight: 4,
      category: 'motion',
      time: '03:24 AM',
      badge: 'Motion',
      title: 'Baby Rolled to Side',
      subtitle: 'Motion detected in crib center • Settled in 40s',
      trailingLabel: '30s Clip',
      icon: Icons.transfer_within_a_station,
      hasVideoClip: true,
    ),
    _TimelineEvent(
      id: 'sound_1',
      sortOrderWeight: 3,
      category: 'sound',
      time: '01:15 AM',
      badge: 'Sound • 48 dB',
      title: 'Mild Stir & Sigh',
      subtitle: 'Brief sleep vocalization detected, settled without crying',
      trailingLabel: '',
      icon: Icons.mic,
      tags: ['Skin Temp: 36.8°C', 'Ambient noise 32 dB'],
    ),
    _TimelineEvent(
      id: 'sleep_1',
      sortOrderWeight: 2,
      category: 'motion',
      time: '22:30 PM',
      badge: 'Sleep Onset',
      title: 'Fell Asleep in Crib',
      subtitle: 'Smart sensor registered regular breathing (26 rpm)',
      trailingLabel: 'Sleep Start',
      icon: Icons.bedtime,
    ),
    _TimelineEvent(
      id: 'routine_1',
      sortOrderWeight: 1,
      category: 'temp',
      time: '19:45 PM',
      badge: 'Temp & Routine',
      title: 'Bedtime Routine Initiated',
      subtitle: 'Parent entered room • White noise activated • 21.4°C',
      trailingLabel: '',
      icon: Icons.family_restroom,
      tags: ['Track: Brahms Lullaby (Vol 25%)'],
    ),
  ];

  String _formatScrubTime(double percent) {
    final totalMinutes = ((percent / 100.0) * 1440).floor();
    int hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final ampm = hours >= 12 ? 'PM' : 'AM';
    hours = hours % 12;
    if (hours == 0) hours = 12;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')} $ampm';
  }

  Future<void> openCalendarPicker() async {
    final picked = await AdaptiveDatePicker.show(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      AdaptiveSnackBar.show(
        context,
        message: 'Loaded records for ${picked.month}/${picked.day}',
        type: AdaptiveSnackBarType.success,
      );
    }
  }

  List<_TimelineEvent> get _filteredAndSortedEvents {
    final filtered = _allEvents.where((e) {
      if (widget.activeFilter == 'all') return true;
      return e.category == widget.activeFilter;
    }).toList();

    filtered.sort((a, b) => widget.sortOrder == TimelineSortOrder.newest
        ? b.sortOrderWeight.compareTo(a.sortOrderWeight)
        : a.sortOrderWeight.compareTo(b.sortOrderWeight));
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final currentScrubTime = _formatScrubTime(_scrubPercent);
    final events = _filteredAndSortedEvents;

    return ResponsiveScrollBody(
      children: [
        _DaySelectionHeader(
          dayTitle: _dayFullNames[_selectedDayIndex],
          selectedDayIndex: _selectedDayIndex,
          dayLabels: _days,
          onDayChanged: (i) => setState(() => _selectedDayIndex = i),
          onPickCalendar: openCalendarPicker,
        ),
        const SizedBox(height: 16),
        _VideoPreviewCard(
          currentScrubTime: currentScrubTime,
          isPlaying: _isPlaying,
          onTogglePlay: () => setState(() => _isPlaying = !_isPlaying),
          onShare: () => AdaptiveSnackBar.show(
            context,
            message: 'Exporting clip link...',
            type: AdaptiveSnackBarType.info,
          ),
          onDownload: () => AdaptiveSnackBar.show(
            context,
            message: 'Saving snapshot to album',
            type: AdaptiveSnackBarType.success,
          ),
        ),
        const SizedBox(height: 16),
        _ScrubberCard(
          currentScrubTime: currentScrubTime,
          scrubPercent: _scrubPercent,
          onScrubChanged: (v) => setState(() => _scrubPercent = v),
        ),
        const SizedBox(height: 18),
        _HighlightsHeader(
          eventCount: events.length,
          activeFilter: widget.activeFilter,
          sortOrder: widget.sortOrder,
          onFilterChanged: (key) => widget.onFilterChanged?.call(key),
        ),
        const SizedBox(height: 12),
        for (final event in events) ...[
          _EventCard(
            event: event,
            onNotify: (msg) => AdaptiveSnackBar.show(
              context,
              message: msg,
              type: AdaptiveSnackBarType.info,
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 8),
        _PediatricianShareCard(
          onDownload: () => AdaptiveSnackBar.show(
            context,
            message: 'Downloading 24h Sleep Log PDF...',
            type: AdaptiveSnackBarType.info,
          ),
          onShare: () => AdaptiveSnackBar.show(
            context,
            message: 'Sharing Report with Partner...',
            type: AdaptiveSnackBarType.success,
          ),
        ),
      ],
    );
  }
}

class _DaySelectionHeader extends StatelessWidget {
  const _DaySelectionHeader({
    required this.dayTitle,
    required this.selectedDayIndex,
    required this.dayLabels,
    required this.onDayChanged,
    required this.onPickCalendar,
  });

  final String dayTitle;
  final int selectedDayIndex;
  final List<String> dayLabels;
  final ValueChanged<int> onDayChanged;
  final VoidCallback onPickCalendar;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BABY LEO\'S DAY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.tertiary,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dayTitle,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: onPickCalendar,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.surfaceContainerHigh,
                foregroundColor: colorScheme.onSurface,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: Icon(
                Icons.calendar_month,
                color: colorScheme.primary,
                size: 17,
              ),
              label: const Text(
                'Calendar',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AdaptiveSegmentedControl(
          labels: dayLabels,
          selectedIndex: selectedDayIndex,
          color: colorScheme.primary,
          onValueChanged: onDayChanged,
        ),
      ],
    );
  }
}

class _VideoPreviewCard extends StatelessWidget {
  const _VideoPreviewCard({
    required this.currentScrubTime,
    required this.isPlaying,
    required this.onTogglePlay,
    required this.onShare,
    required this.onDownload,
  });

  final String currentScrubTime;
  final bool isPlaying;
  final VoidCallback onTogglePlay;
  final VoidCallback onShare;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final viewportHeight = MediaQuery.sizeOf(context).height;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colorScheme.primaryFixed.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.videocam_rounded,
                  color: colorScheme.primary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '$currentScrubTime Night Vision',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryFixed.withValues(
                              alpha: 0.6,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Infrared HD',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSecondaryFixedVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Clip duration: 0:45s • Movement onset',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.tertiary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.ios_share,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                onPressed: onShare,
              ),
              IconButton(
                icon: Icon(
                  Icons.download,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                onPressed: onDownload,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: (viewportHeight * 0.28).clamp(160.0, 260.0),
            width: double.infinity,
            decoration: BoxDecoration(
              color: colorScheme.inverseSurface,
              borderRadius: BorderRadius.circular(18),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuDUnhyjm1cBsb4N_TT4VXlHtFrPOOz9x9CqnA0HOh3n4VYYzSEUpi_sce5IVhNLQITlvaTXLF7ydTVFNjvW55Y2lbu36YEcUGTebLixgUDO-n98Yy6AezL78Ld2aqhUue8RVu5uIlW_LK_ycZHaHvGQdALlY3yOGNkUFWP4kSYaOgItXmjcmeDYuzIrH4v91nIC58QwOqLnHByYXsouipafj9LV6z4qLKn2VLlYW2V2u8GzBEONGu8',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: colorScheme.inverseSurface,
                    child: const Center(
                      child: Icon(
                        Icons.bedtime,
                        color: Colors.white54,
                        size: 48,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryFixed,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'REC • $currentScrubTime',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.air, color: Colors.white, size: 12),
                        SizedBox(width: 4),
                        Text(
                          '21.4°C',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: InkWell(
                    onTap: onTogglePlay,
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                        color: colorScheme.primary,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.nights_stay,
                          color: colorScheme.primaryFixed,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            'Baby peacefully repositioned to side',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '1080p IR',
                          style: TextStyle(
                            color: colorScheme.primaryFixed,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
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

class _ScrubberCard extends StatelessWidget {
  const _ScrubberCard({
    required this.currentScrubTime,
    required this.scrubPercent,
    required this.onScrubChanged,
  });

  final String currentScrubTime;
  final double scrubPercent;
  final ValueChanged<double> onScrubChanged;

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
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bedtime, size: 13, color: colorScheme.tertiary),
                  const SizedBox(width: 4),
                  Text(
                    '00:00 (Night)',
                    style: TextStyle(fontSize: 11, color: colorScheme.tertiary),
                  ),
                ],
              ),
              Text(
                'Scrub: $currentScrubTime',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.wb_sunny, size: 13, color: colorScheme.tertiary),
                  const SizedBox(width: 4),
                  Text(
                    '23:59 (Today)',
                    style: TextStyle(fontSize: 11, color: colorScheme.tertiary),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 20,
              child: Row(
                children: [
                  Expanded(
                    flex: 28,
                    child: Container(
                      color: colorScheme.primaryFixedDim.withValues(alpha: 0.7),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Container(color: colorScheme.secondaryContainer),
                  ),
                  Expanded(
                    flex: 22,
                    child: Container(
                      color: colorScheme.primaryFixedDim.withValues(alpha: 0.6),
                    ),
                  ),
                  Expanded(
                    flex: 8,
                    child: Container(color: colorScheme.tertiaryFixed),
                  ),
                  Expanded(
                    flex: 15,
                    child: Container(color: colorScheme.surfaceContainerHighest),
                  ),
                  Expanded(
                    flex: 3,
                    child: Container(color: colorScheme.errorContainer),
                  ),
                  Expanded(
                    flex: 12,
                    child: Container(
                      color: colorScheme.primaryFixedDim.withValues(alpha: 0.8),
                    ),
                  ),
                  Expanded(
                    flex: 8,
                    child: Container(color: colorScheme.surfaceContainerHigh),
                  ),
                ],
              ),
            ),
          ),
          AdaptiveSlider(
            value: scrubPercent,
            min: 0.0,
            max: 100.0,
            activeColor: colorScheme.primary,
            onChanged: onScrubChanged,
          ),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _LegendDot(label: 'Sleep', color: colorScheme.primaryFixedDim),
              _LegendDot(label: 'Movement', color: colorScheme.secondaryContainer),
              _LegendDot(label: 'Cry & Sound', color: colorScheme.errorContainer),
              _LegendDot(label: 'Feed / Care', color: colorScheme.tertiaryFixed),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _HighlightsHeader extends StatelessWidget {
  const _HighlightsHeader({
    required this.eventCount,
    required this.activeFilter,
    required this.sortOrder,
    required this.onFilterChanged,
  });

  final int eventCount;
  final String activeFilter;
  final TimelineSortOrder sortOrder;
  final ValueChanged<String> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final sortLabel =
        sortOrder == TimelineSortOrder.newest ? 'Newest' : 'Oldest';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Logged Highlights',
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
              '$eventCount events • $sortLabel',
              style: TextStyle(fontSize: 12, color: colorScheme.tertiary),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChipPill(
                label: 'All Events',
                selected: activeFilter == 'all',
                onTap: () => onFilterChanged('all'),
              ),
              const SizedBox(width: 8),
              _FilterChipPill(
                label: 'Motion Only',
                selected: activeFilter == 'motion',
                onTap: () => onFilterChanged('motion'),
              ),
              const SizedBox(width: 8),
              _FilterChipPill(
                label: 'Crying & Sounds',
                selected: activeFilter == 'sound',
                onTap: () => onFilterChanged('sound'),
              ),
              const SizedBox(width: 8),
              _FilterChipPill(
                label: 'Temp & Routine',
                selected: activeFilter == 'temp',
                onTap: () => onFilterChanged('temp'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? colorScheme.onSurface : colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? colorScheme.surface
                : colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.onNotify});

  final _TimelineEvent event;
  final ValueChanged<String> onNotify;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSound = event.category == 'sound';
    final isMotion = event.category == 'motion';
    final bgColor = isSound
        ? colorScheme.errorContainer.withValues(alpha: 0.7)
        : (isMotion ? colorScheme.secondaryFixed : colorScheme.tertiaryFixed);
    final iconColor = isSound
        ? colorScheme.onErrorContainer
        : (isMotion ? colorScheme.onSecondaryFixed : colorScheme.onTertiaryFixed);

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
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(event.icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          event.time,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          event.badge,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: iconColor,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      event.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      event.subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.tertiary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (event.trailingLabel.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  event.trailingLabel,
                  style: TextStyle(fontSize: 11, color: colorScheme.tertiary),
                ),
              ],
            ],
          ),
          if (event.hasVideoClip) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.play_circle_fill,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Auto-Recorded HD Clip',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Room: 21.4°C • Stable breathing',
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.tertiary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 12,
                          children: [
                            InkWell(
                              onTap: () => onNotify('Playing 30s event clip'),
                              child: Text(
                                'Play Clip',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => onNotify('Share event clip'),
                              child: Text(
                                'Share',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colorScheme.tertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (event.tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final tag in event.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PediatricianShareCard extends StatelessWidget {
  const _PediatricianShareCard({
    required this.onDownload,
    required this.onShare,
  });

  final VoidCallback onDownload;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.primaryFixed.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pediatric Sleep Report Ready',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      'Export tonight\'s full video timeline summary or send directly to pediatrician/partner.',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ResponsiveColumns(
            minItemWidth: 130,
            maxColumns: 2,
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton(
                onPressed: onDownload,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: colorScheme.onSurface,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'Download Log',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              ElevatedButton(
                onPressed: onShare,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'Share Report',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
