import 'package:baby_bed/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('LullabyCare adaptive navigation, app bar, and back navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LullabyCareApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Verify AdaptiveAppBar title on initial tab
    expect(find.text('LullabyCare'), findsOneWidget);

    // Verify all 4 bottom tabs exist
    expect(find.text('Live Cam'), findsOneWidget);
    expect(find.text('Vitals'), findsOneWidget);
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('Motion Alarm'), findsOneWidget);

    // Navigate across all tabs
    await tester.tap(find.text('Vitals'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.sort_rounded), findsOneWidget);

    await tester.tap(find.text('Timeline'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.sort_rounded), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_rounded), findsOneWidget);

    await tester.tap(find.text('Motion Alarm'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.sort_rounded), findsOneWidget);

    // Open Profile & verify back navigation
    await tester.tap(find.byIcon(Icons.account_circle_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Guardian Profile'), findsOneWidget);

    // Pop back to main shell
    await tester.tap(find.byIcon(Icons.check_circle_outline_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Motion Alarm'), findsWidgets);
  });

  testWidgets('Responsive layout fits compact, landscape, and tablet ratios',
      (WidgetTester tester) async {
    const viewports = [
      Size(320, 568), // Compact iPhone SE
      Size(393, 852), // Standard iPhone
      Size(844, 390), // Landscape phone
      Size(1024, 768), // iPad / Tablet
    ];

    for (final size in viewports) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(const LullabyCareApp());
      await tester.pump(const Duration(milliseconds: 200));
      final initErr = tester.takeException();
      expect(initErr, isNull, reason: 'Initial render at $size: $initErr');

      for (final tab in const ['Vitals', 'Timeline', 'Motion Alarm', 'Live Cam']) {
        final errors = <FlutterErrorDetails>[];
        final prevOnError = FlutterError.onError;
        FlutterError.onError = errors.add;
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 200));
        FlutterError.onError = prevOnError;
        expect(
          errors,
          isEmpty,
          reason:
              'Tab $tab at $size: ${errors.map((e) => e.exceptionAsString()).join('; ')}',
        );
      }
    }

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
