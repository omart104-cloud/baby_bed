import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  int _selectedDayIndex = 2; // 0: Tue, Oct 22, 1: Yesterday, 2: Today
  double _scrubPercent = 14.2; // ~03:25 AM
  bool _isPlaying = false;
  String _activeFilter = 'all'; // 'all', 'motion', 'sound', 'temp'

  final List<String> _days = [
    'Tue, Oct 22',
    'Yesterday, Oct 23',
    'Today, Oct 24',
  ];

  String _formatScrubTime(double percent) {
    final totalMinutes = ((percent / 100.0) * 1440).floor();
    int hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final ampm = hours >= 12 ? 'PM' : 'AM';
    hours = hours % 12;
    if (hours == 0) hours = 12;
    final formattedMin = minutes.toString().padLeft(2, '0');
    final formattedHr = hours.toString().padLeft(2, '0');
    return '$formattedHr:$formattedMin $ampm';
  }

  void _showCalendarPicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: LullabyColors.primary,
              onPrimary: Colors.white,
              surface: LullabyColors.surfaceContainerLowest,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Loaded records for ${picked.month}/${picked.day}'),
          backgroundColor: LullabyColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentScrubTime = _formatScrubTime(_scrubPercent);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Day Selection Section
        _buildDaySelectionHeader(),
        const SizedBox(height: 16),

        // Scrubbable Video History Visualizer & Preview
        _buildVideoPreviewCard(currentScrubTime),
        const SizedBox(height: 18),

        // 24-Hour Scrubber Bar & Legend
        _buildScrubberBar(currentScrubTime),
        const SizedBox(height: 20),

        // Logged Highlights & Filters
        _buildHighlightsHeader(),
        const SizedBox(height: 12),

        // Event Log Feed
        _buildEventFeed(),
        const SizedBox(height: 18),

        // Collaborative Pediatrician / Partner Share Action Drawer
        _buildPediatricianShareDrawer(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildDaySelectionHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BABY LEO\'S DAY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: LullabyColors.tertiary,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _days[_selectedDayIndex],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: LullabyColors.onSurface,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _showCalendarPicker,
              style: ElevatedButton.styleFrom(
                backgroundColor: LullabyColors.surfaceContainerHigh,
                foregroundColor: LullabyColors.onSurface,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(Icons.calendar_month,
                  color: LullabyColors.primary, size: 17),
              label: const Text(
                'Calendar',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Day Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_days.length, (index) {
              final isSelected = _selectedDayIndex == index;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => setState(() => _selectedDayIndex = index),
                  borderRadius: BorderRadius.circular(24),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? LullabyColors.primary
                          : LullabyColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: LullabyColors.primary
                                    .withValues(alpha: 0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        if (isSelected) ...[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: LullabyColors.primaryFixed,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          _days[index],
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : LullabyColors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoPreviewCard(String currentScrubTime) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        children: [
          // Player Card Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: LullabyColors.primaryFixed.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.videocam_rounded,
                          color: LullabyColors.primary, size: 19),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$currentScrubTime Night Vision',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: LullabyColors.onSurface,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: LullabyColors.secondaryFixed
                                  .withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Infrared HD',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: LullabyColors.onSecondaryFixedVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Clip duration: 0:45s • Movement onset',
                        style: TextStyle(
                          fontSize: 11,
                          color: LullabyColors.tertiary,
                        ),
                      ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.ios_share,
                        size: 18, color: LullabyColors.onSurfaceVariant),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Exporting clip link...')),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.download,
                        size: 18, color: LullabyColors.onSurfaceVariant),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Saving snapshot to album')),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Mini Video Preview Window
          Container(
            height: 190,
            width: double.infinity,
            decoration: BoxDecoration(
              color: LullabyColors.inverseSurface,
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
                    color: const Color(0xFF262C29),
                    child: const Center(
                      child: Icon(Icons.bedtime, color: Colors.white54, size: 48),
                    ),
                  ),
                ),
                // Overlaid badges
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: LullabyColors.secondaryFixed,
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
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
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
                // Center Play Button
                Center(
                  child: InkWell(
                    onTap: () => setState(() => _isPlaying = !_isPlaying),
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                        color: LullabyColors.primary,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                // Bottom Sparkle / Tag
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.nights_stay,
                                color: LullabyColors.primaryFixed, size: 14),
                            SizedBox(width: 6),
                            Text(
                              'Baby peacefully repositioned to side',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '1080p IR',
                          style: TextStyle(
                            color: LullabyColors.primaryFixed,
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

  Widget _buildScrubberBar(String currentScrubTime) {
    return Container(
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
              const Row(
                children: [
                  Icon(Icons.bedtime, size: 13, color: LullabyColors.tertiary),
                  SizedBox(width: 4),
                  Text('00:00 (Night)',
                      style: TextStyle(fontSize: 11, color: LullabyColors.tertiary)),
                ],
              ),
              Text(
                'Current Scrub: $currentScrubTime',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: LullabyColors.primary,
                ),
              ),
              const Row(
                children: [
                  Icon(Icons.wb_sunny, size: 13, color: LullabyColors.tertiary),
                  SizedBox(width: 4),
                  Text('23:59 (Today)',
                      style: TextStyle(fontSize: 11, color: LullabyColors.tertiary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Colored segments track bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 20,
              child: Row(
                children: [
                  // Sleep 00:00 - 03:20 (28%)
                  Expanded(
                    flex: 28,
                    child: Container(
                      color: LullabyColors.primaryFixedDim.withValues(alpha: 0.7),
                    ),
                  ),
                  // Motion 03:24 (4%)
                  Expanded(
                    flex: 4,
                    child: Container(
                      color: LullabyColors.secondaryContainer,
                    ),
                  ),
                  // Sleep 03:40 - 06:30 (22%)
                  Expanded(
                    flex: 22,
                    child: Container(
                      color: LullabyColors.primaryFixedDim.withValues(alpha: 0.6),
                    ),
                  ),
                  // Feeding 06:30 - 07:15 (8%)
                  Expanded(
                    flex: 8,
                    child: Container(
                      color: LullabyColors.tertiaryFixed,
                    ),
                  ),
                  // Play 07:15 - 10:00 (15%)
                  Expanded(
                    flex: 15,
                    child: Container(
                      color: LullabyColors.surfaceContainerHighest,
                    ),
                  ),
                  // Cry event (3%)
                  Expanded(
                    flex: 3,
                    child: Container(
                      color: LullabyColors.errorContainer,
                    ),
                  ),
                  // Nap (12%)
                  Expanded(
                    flex: 12,
                    child: Container(
                      color: LullabyColors.primaryFixedDim.withValues(alpha: 0.8),
                    ),
                  ),
                  // Rest of day (8%)
                  Expanded(
                    flex: 8,
                    child: Container(
                      color: LullabyColors.surfaceContainerHigh,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Interactive Scrub Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: LullabyColors.primary,
              inactiveTrackColor: Colors.transparent,
              thumbColor: LullabyColors.primary,
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: _scrubPercent,
              min: 0.0,
              max: 100.0,
              onChanged: (val) {
                setState(() => _scrubPercent = val);
              },
            ),
          ),

          // Color Legend
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _buildLegendItem('Sleep', LullabyColors.primaryFixedDim),
              _buildLegendItem('Movement', LullabyColors.secondaryContainer),
              _buildLegendItem('Cry & Sound', LullabyColors.errorContainer),
              _buildLegendItem('Feed / Care', LullabyColors.tertiaryFixed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: LullabyColors.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightsHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Logged Highlights',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: LullabyColors.onSurface,
              ),
            ),
            Text(
              '14 events detected',
              style: TextStyle(
                fontSize: 12,
                color: LullabyColors.tertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Filter pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterPill('All Events', 'all'),
              const SizedBox(width: 8),
              _buildFilterPill('Motion Only', 'motion'),
              const SizedBox(width: 8),
              _buildFilterPill('Crying & Sounds', 'sound'),
              const SizedBox(width: 8),
              _buildFilterPill('Temp Alerts', 'temp'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterPill(String title, String key) {
    final isSelected = _activeFilter == key;
    return InkWell(
      onTap: () => setState(() => _activeFilter = key),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? LullabyColors.onSurface : LullabyColors.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? LullabyColors.surface : LullabyColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildEventFeed() {
    final List<Widget> cards = [];

    // Card 1: Motion
    if (_activeFilter == 'all' || _activeFilter == 'motion') {
      cards.add(
        Container(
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
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: LullabyColors.secondaryFixed,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.transfer_within_a_station,
                              color: LullabyColors.onSecondaryFixed, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    '03:24 AM',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: LullabyColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: LullabyColors.secondaryFixed
                                          .withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Motion',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: LullabyColors.onSecondaryFixedVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Text(
                                'Baby Rolled to Side',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: LullabyColors.onSurface,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Text(
                                'Motion detected in crib center • Settled in 40s',
                                style: TextStyle(
                                  fontSize: 11,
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
                  const Text('30s Clip',
                      style: TextStyle(
                          fontSize: 11, color: LullabyColors.tertiary)),
                ],
              ),
              const SizedBox(height: 12),
              // Thumbnail preview & action
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: LullabyColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 72,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuCJJwGtFHZmWK7wp-EAh20uM0hMZfOakhcXEfWsFmYoYzqTD0iMzNMINyb29ZIIcwVeKr8xCL1BDsHZXJ6kt7jlZbcnQuz8J8xRaxR1NrN8nu1P-jLMXtfrHDPO7pZvVDbjrFSFojoq6r4rvW9Vk6tCApnOx_W361SgVHdUDUFIkrbe8r0fr3ZJ7YhA1nytsShxfuv29w3ZqInE0YFCJ2jxwzTVNtydVtfBOI3nyVI3dqJ0SgQq8eU',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: Colors.black54,
                              child: const Icon(Icons.nightlight, color: Colors.white, size: 24),
                            ),
                          ),
                          const Center(
                            child: Icon(Icons.play_circle_fill,
                                color: Colors.white, size: 24),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Auto-Recorded HD Clip',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: LullabyColors.onSurface,
                            ),
                          ),
                          const Text(
                            'Room: 21.4°C • Stable breathing',
                            style: TextStyle(
                              fontSize: 11,
                              color: LullabyColors.tertiary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Playing 30s event clip')),
                                  );
                                },
                                child: const Row(
                                  children: [
                                    Icon(Icons.smart_display,
                                        size: 13, color: LullabyColors.primary),
                                    SizedBox(width: 4),
                                    Text(
                                      'Play Clip',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: LullabyColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text('•',
                                  style: TextStyle(color: LullabyColors.outlineVariant)),
                              const SizedBox(width: 10),
                              InkWell(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Share event clip')),
                                  );
                                },
                                child: const Row(
                                  children: [
                                    Icon(Icons.share,
                                        size: 13, color: LullabyColors.tertiary),
                                    SizedBox(width: 4),
                                    Text(
                                      'Share',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: LullabyColors.tertiary,
                                      ),
                                    ),
                                  ],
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
          ),
        ),
      );
    }

    // Card 2: Sound
    if (_activeFilter == 'all' || _activeFilter == 'sound') {
      cards.add(
        Container(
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
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: LullabyColors.errorContainer.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mic,
                        color: LullabyColors.onErrorContainer, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '01:15 AM',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: LullabyColors.onSurface,
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Sound • 48 dB',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: LullabyColors.onErrorContainer,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Mild Stir & Sigh',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: LullabyColors.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Brief sleep vocalization detected, settled without crying',
                          style: TextStyle(
                            fontSize: 11,
                            color: LullabyColors.tertiary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: LullabyColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.device_thermostat,
                            size: 13, color: LullabyColors.primary),
                        SizedBox(width: 4),
                        Text('Skin Temp: 36.8°C',
                            style: TextStyle(
                                fontSize: 11,
                                color: LullabyColors.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: LullabyColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.graphic_eq,
                            size: 13, color: LullabyColors.primary),
                        SizedBox(width: 4),
                        Text('Ambient noise 32 dB',
                            style: TextStyle(
                                fontSize: 11,
                                color: LullabyColors.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    // Card 3: Sleep Onset
    if (_activeFilter == 'all' || _activeFilter == 'motion') {
      cards.add(
        Container(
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: LullabyColors.primaryFixed,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bedtime,
                          color: LullabyColors.onPrimaryFixed, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '22:30 PM',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: LullabyColors.onSurface,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Sleep Onset',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: LullabyColors.primary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Fell Asleep in Crib',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: LullabyColors.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Smart sensor registered regular breathing (26 rpm)',
                            style: TextStyle(
                              fontSize: 11,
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
              const Text('Sleep Start',
                  style: TextStyle(fontSize: 11, color: LullabyColors.tertiary)),
            ],
          ),
        ),
      );
    }

    // Card 4: Routine
    if (_activeFilter == 'all' || _activeFilter == 'sound') {
      cards.add(
        Container(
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
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: LullabyColors.tertiaryFixed,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.family_restroom,
                        color: LullabyColors.onTertiaryFixed, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '19:45 PM',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: LullabyColors.onSurface,
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Routine',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: LullabyColors.tertiary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Bedtime Routine Initiated',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: LullabyColors.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Parent entered room • White noise activated',
                          style: TextStyle(
                            fontSize: 11,
                            color: LullabyColors.tertiary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LullabyColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Track: Brahms Lullaby (Volume 25%)',
                  style: TextStyle(
                      fontSize: 11, color: LullabyColors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: cards
          .map((c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: c))
          .toList(),
    );
  }

  Widget _buildPediatricianShareDrawer() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LullabyColors.primaryFixed.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: LullabyColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pediatric Sleep Report Ready',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: LullabyColors.onSurface,
                      ),
                    ),
                    Text(
                      'Export tonight\'s full video timeline summary or send directly to pediatrician/partner.',
                      style: TextStyle(
                        fontSize: 11,
                        color: LullabyColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Downloading 24h Sleep Log PDF...')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: LullabyColors.onSurface,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Download Log',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sharing Report with Partner...')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LullabyColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Share Report',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
