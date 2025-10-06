// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:booking_app/providers/auth_provider.dart';
import 'package:booking_app/services/bnb_service.dart';
import 'package:booking_app/main.dart';

void main() {
  testWidgets('App initializes properly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Wait for any animations to complete
    await tester.pumpAndSettle();

    // Verify app launches without errors and basic structure is there
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}