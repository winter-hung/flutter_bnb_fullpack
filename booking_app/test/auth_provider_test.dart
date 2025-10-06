// Tests for the AuthProvider
import 'package:flutter_test/flutter_test.dart';
import 'package:booking_app/providers/auth_provider.dart';

void main() {
  group('AuthProvider', () {
    late AuthProvider authProvider;

    setUp(() {
      authProvider = AuthProvider();
    });

    test('initial state should have null token', () {
      expect(authProvider.token, null);
    });

    test('setToken should update token value', () {
      const testToken = 'test-token-value';
      authProvider.setToken(testToken);
      expect(authProvider.token, testToken);
    });

    test('logout should set token to null', () {
      // First set a token
      authProvider.setToken('test-token-value');
      expect(authProvider.token, 'test-token-value');

      // Then logout
      authProvider.logout();
      expect(authProvider.token, null);
    });
  });
}