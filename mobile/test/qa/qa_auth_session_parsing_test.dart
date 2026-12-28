import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';

void main() {
  group('QA — AuthSession.fromJson', () {
    test('parses tokens and nested user object', () {
      final session = AuthSession.fromJson({
        'access_token': 'acc.jwt.token',
        'refresh_token': 'ref.jwt.token',
        'user': {
          'user_id': 'u-1',
          'full_name': 'Kasun Silva',
          'email': 'kasun.silva@gmail.com',
          'phone': '+94771112222',
          'role': 'CUSTOMER',
        },
      });
      expect(session.accessToken, 'acc.jwt.token');
      expect(session.refreshToken, 'ref.jwt.token');
      expect(session.user.fullName, 'Kasun Silva');
      expect(session.user.userId, 'u-1');
    });

    test('handles missing tokens and null user payload gracefully', () {
      final session = AuthSession.fromJson({'user': null});
      expect(session.accessToken, '');
      expect(session.refreshToken, '');
      expect(session.user.role, 'CUSTOMER');
      expect(session.user.firstName, 'there');
    });
  });
}
