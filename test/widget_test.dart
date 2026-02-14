import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/main.dart';

void main() {
  testWidgets('GlucoPatch smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: GlucoPatchApp()));

    // Verify that the Dashboard title is present
    expect(find.text('Your Metabolism'), findsOneWidget);

    // Verify Scan button is present
    expect(find.text('Scan Now'), findsOneWidget);
  });
}
