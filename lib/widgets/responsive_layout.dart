import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';

/// Breakpoint classification for responsive layouts across all screen ratios.
enum ViewportClass { compact, medium, expanded }

/// Helpers for adapting spacing, columns, and aspect ratios to any screen size.
class ResponsiveSpec {
  const ResponsiveSpec({
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  ViewportClass get viewportClass {
    if (width < 380) return ViewportClass.compact;
    if (width < 680) return ViewportClass.medium;
    return ViewportClass.expanded;
  }

  bool get isCompact => viewportClass == ViewportClass.compact;
  bool get isExpanded => viewportClass == ViewportClass.expanded;
  bool get isLandscape => width > height;

  double get horizontalPadding {
    switch (viewportClass) {
      case ViewportClass.compact:
        return 12;
      case ViewportClass.medium:
        return 16;
      case ViewportClass.expanded:
        return 24;
    }
  }

  double get sectionGap => isCompact ? 12 : 16;

  /// Extra bottom padding so scrollable content clears the floating
  /// iOS 26 Liquid Glass tab bar cleanly on every device ratio.
  double get bottomClearance => PlatformInfo.isIOS26OrHigher() ? 108 : 28;
}

/// Centers content on wide/tablet viewports, applies safe areas, and guarantees
/// zero horizontal overflow on narrow screens (e.g. 320px) and landscape phones.
class ResponsiveScrollBody extends StatelessWidget {
  const ResponsiveScrollBody({
    super.key,
    required this.children,
    this.maxContentWidth = 880,
    this.includeBottomTabClearance = true,
  });

  final List<Widget> children;
  final double maxContentWidth;
  final bool includeBottomTabClearance;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return SafeArea(
      top: false,
      bottom: !includeBottomTabClearance,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final spec = ResponsiveSpec(
            width: constraints.maxWidth,
            height: size.height,
          );
          final bottomPad = includeBottomTabClearance
              ? spec.bottomClearance
              : 24.0;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxContentWidth),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  spec.horizontalPadding,
                  12,
                  spec.horizontalPadding,
                  bottomPad,
                ),
                children: children,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Lays out children in a responsive multi-column grid that automatically
/// collapses to fewer columns on narrow viewports to prevent RenderFlex overflow.
class ResponsiveColumns extends StatelessWidget {
  const ResponsiveColumns({
    super.key,
    required this.children,
    this.minItemWidth = 150,
    this.maxColumns = 2,
    this.spacing = 12,
    this.runSpacing = 12,
  });

  final List<Widget> children;
  final double minItemWidth;
  final int maxColumns;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final computed = ((available + spacing) / (minItemWidth + spacing))
            .floor()
            .clamp(1, maxColumns);

        if (computed <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) SizedBox(height: runSpacing),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (int i = 0; i < children.length; i += computed) {
          final slice = children.sublist(
            i,
            (i + computed).clamp(0, children.length),
          );
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int j = 0; j < computed; j++) ...[
                    Expanded(
                      child: j < slice.length
                          ? slice[j]
                          : const SizedBox.shrink(),
                    ),
                    if (j < computed - 1) SizedBox(width: spacing),
                  ],
                ],
              ),
            ),
          );
          if (i + computed < children.length) {
            rows.add(SizedBox(height: runSpacing));
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
