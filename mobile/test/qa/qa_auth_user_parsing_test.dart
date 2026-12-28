import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';

void main() {
  group('QA — AuthUser.fromJson & firstName', () {
    test('parses complete backend payload accurately', () {
      final user = AuthUser.fromJson({
        'user_id': 'u-100',
        'full_name': 'Rishikesan Kumar',
        'phone': '+94771234567',
        'email': 'rishikesan.wow@gmail.com',
        'role': 'ADMIN',
        'ai_credits': 5,
        'loyalty_points': 1250,
        'loyalty_tier': 'GOLD',
      });
      expect(user.userId, 'u-100');
      expect(user.fullName, 'Rishikesan Kumar');
      expect(user.phone, '+94771234567');
      expect(user.email, 'rishikesan.wow@gmail.com');
      expect(user.role, 'ADMIN');
      expect(user.aiCredits, 5);
      expect(user.loyaltyPoints, 1250);
      expect(user.loyaltyTier, 'GOLD');
      expect(user.firstName, 'Rishikesan');
    });

    test('applies safe defaults for missing fields and empty map', () {
      final user = AuthUser.fromJson(const {});
      expect(user.userId, '');
      expect(user.fullName, '');
      expect(user.role, 'CUSTOMER');
      expect(user.aiCredits, 0);
      expect(user.loyaltyPoints, 0);
      expect(user.loyaltyTier, 'SILVER');
      expect(user.firstName, 'there');
    });

    test('handles double numeric coercion and multi-space names', () {
      final user = AuthUser.fromJson({
        'full_name': '   Dilani   Perera   ',
        'ai_credits': 2.0,
        'loyalty_points': 750.9,
      });
      expect(user.aiCredits, 2);
      expect(user.loyaltyPoints, 750);
      expect(user.firstName, 'Dilani');
    });

    test('firstName falls back to "there" for whitespace-only full names', () {
      const user = AuthUser(
        userId: '1',
        fullName: '     ',
        phone: '+94770000000',
        email: 'a@gmail.com',
        role: 'CUSTOMER',
      );
      expect(user.firstName, 'there');
    });
  });
}
