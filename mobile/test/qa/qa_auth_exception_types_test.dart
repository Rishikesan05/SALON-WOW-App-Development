import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';

void main() {
  group('QA — AuthException & AuthFailureType', () {
    test('covers all expected failure categories', () {
      expect(AuthFailureType.values, containsAll([
        AuthFailureType.accountNotFound,
        AuthFailureType.invalidCredentials,
        AuthFailureType.conflict,
        AuthFailureType.validation,
        AuthFailureType.network,
        AuthFailureType.unknown,
      ]));
    });

    test('toString includes failure type and message for logging', () {
      const ex = AuthException(
        AuthFailureType.invalidCredentials,
        'Invalid email or password',
      );
      expect(ex.toString(), contains('invalidCredentials'));
      expect(ex.toString(), contains('Invalid email or password'));
      expect(ex, isA<Exception>());
    });
  });
}
