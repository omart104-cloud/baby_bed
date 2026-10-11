import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:baby_bed/main.dart';

void main() {
  testWidgets('LullabyCare app smoke test and navigation verification',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LullabyCareApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Verify app header
    expect(find.text('LullabyCare'), findsOneWidget);

    // Verify all 4 tabs exist
    expect(find.text('Live Cam'), findsOneWidget);
    expect(find.text('Vitals'), findsOneWidget);
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('Motion Alarm'), findsOneWidget);

    // Verify initial screen icons
    expect(find.byIcon(Icons.videocam_rounded), findsOneWidget);

    // Tap on Vitals tab
    await tester.tap(find.text('Vitals'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.thermostat_rounded), findsOneWidget);

    // Tap on Timeline tab
    await tester.tap(find.text('Timeline'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.history_rounded), findsOneWidget);

    // Tap on Motion Alarm tab
    await tester.tap(find.text('Motion Alarm'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.notifications_active_rounded), findsOneWidget);

    // Tap back to Live Cam
    await tester.tap(find.text('Live Cam'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.videocam_rounded), findsOneWidget);
  });
}
