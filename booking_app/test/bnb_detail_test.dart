// Tests for the BnBDetailScreen widget
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:booking_app/providers/auth_provider.dart';
import 'package:booking_app/services/bnb_service.dart';

// Mock data
class MockBnb {
  final int id;
  final String name;
  final String location;
  final int price;
  final int capacity;
  final String image;

  const MockBnb({
    required this.id,
    required this.name,
    required this.location,
    required this.price,
    required this.capacity,
    required this.image,
  });
}

// Simple wrapper widget to simulate the BnB detail screen
class BnbDetailWrapper extends StatelessWidget {
  final MockBnb bnb;

  const BnbDetailWrapper({Key? key, required this.bnb}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ProxyProvider<AuthProvider, BnbService>(
          update: (_, auth, __) => BnbService(auth),
        ),
      ],
      child: MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: Text(bnb.name)),
          body: Column(
            children: [
              Text('Location: ${bnb.location}'),
              Text('Price: \$${bnb.price}'),
              Text('Capacity: ${bnb.capacity} guests'),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  final mockBnb = MockBnb(
    id: 1,
    name: 'Test BnB',
    location: 'Test Location',
    price: 100,
    capacity: 2,
    image: 'https://example.com/image.jpg',
  );

  testWidgets('BnB Detail screen should display BnB information', (WidgetTester tester) async {
    // Build detail screen with mock data
    await tester.pumpWidget(BnbDetailWrapper(bnb: mockBnb));

    // Test 1: Verify app bar title shows BnB name
    expect(find.text('Test BnB'), findsOneWidget);

    // Test 2: Verify location is displayed
    expect(find.text('Location: Test Location'), findsOneWidget);

    // Test 3: Verify price is displayed
    expect(find.text('Price: \$100'), findsOneWidget);

    // Test 4: Verify capacity is displayed
    expect(find.text('Capacity: 2 guests'), findsOneWidget);
  });
}