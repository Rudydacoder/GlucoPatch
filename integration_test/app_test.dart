import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:glucopatch/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('verify dashboard loads and navigation works', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify Dashboard is showing
      expect(find.text('Your Metabolism'), findsOneWidget);
      expect(find.text('Scan Now'), findsOneWidget);

      // Verify Navigation to Analytics
      final analyticsIcon = find.byIcon(Icons.analytics_outlined);
      if (analyticsIcon.evaluate().isNotEmpty) {
        await tester.tap(analyticsIcon);
      } else {
        // Fallback for mobile navigation bar if icon differs
        await tester.tap(find.text('Trends'));
      }
      await tester.pumpAndSettle();

      expect(find.text('Health Analytics'), findsOneWidget);
      expect(find.text('Glucose Trends'), findsOneWidget);

      // Verify Navigation back to Dashboard
      final dashboardIcon = find.byIcon(Icons.dashboard_outlined);
      if (dashboardIcon.evaluate().isNotEmpty) {
        await tester.tap(dashboardIcon);
      } else {
        await tester.tap(find.text('Home'));
      }
      await tester.pumpAndSettle();

      expect(find.text('Your Metabolism'), findsOneWidget);
    });
  });
}
