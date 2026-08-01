// This is a basic Flutter widget test.
// Tests will be added as the app grows.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:f1_hub/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const F1HubApp());

    // Verify the app loads without errors
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
