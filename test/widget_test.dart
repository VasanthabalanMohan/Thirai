import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thirai_app/main.dart';

void main() {
  testWidgets('Thirai App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We pass a simple Scaffold to satisfy the required 'startScreen'[cite: 3].
    await tester.pumpWidget(const ThiraiApp());

    // Verify that our app initializes correctly.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
