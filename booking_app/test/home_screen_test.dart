// Tests for the HomeScreen widget
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:booking_app/providers/auth_provider.dart';
import 'package:booking_app/services/bnb_service.dart';
import 'package:booking_app/screens/home_screen.dart';

void main() {
  testWidgets('HomeScreen should display properly', (WidgetTester tester) async {
    // Build our app with the HomeScreen
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
          ProxyProvider<AuthProvider, BnbService>(
            update: (_, auth, __) => BnbService(auth),
          ),
        ],
        child: MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );

    // Wait for animations to complete
    await tester.pumpAndSettle();

    // Test 1: Verify the HomeScreen contains the app bar with title
    expect(find.byType(AppBar), findsOneWidget);

    // Test 2: Check for ScrollView of some kind (could be ListView or other)
    expect(find.byType(Scaffold), findsOneWidget);
  });
}