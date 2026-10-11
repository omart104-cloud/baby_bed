import 'package:flutter_test/flutter_test.dart';
import 'package:baby_bed/main.dart';

void main() {
  testWidgets('LullabyCare app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LullabyCareApp());
    expect(find.text('LullabyCare'), findsOneWidget);
    expect(find.text('Live Cam'), findsOneWidget);
    expect(find.text('Vitals'), findsOneWidget);
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('Motion Alarm'), findsOneWidget);
  });
}
