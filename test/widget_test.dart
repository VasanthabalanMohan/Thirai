import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thirai_app/main.dart';

void main() {
  testWidgets('Thirai App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(ThiraiApp(authStateChanges: Stream.value(null)));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
