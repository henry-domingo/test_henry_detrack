import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_detrack_henryjr/app.dart';
import 'package:flutter_detrack_henryjr/core/di/injection.dart';

void main() {
  testWidgets('Shows start tracking UI', (WidgetTester tester) async {
    await setupInjection();
    await tester.pumpWidget(const DetrackApp());

    expect(find.text('Start Tracking'), findsOneWidget);
    expect(find.text('Most recent:'), findsOneWidget);
  });
}
