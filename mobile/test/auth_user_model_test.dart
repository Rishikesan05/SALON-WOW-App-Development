import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';

void main() {
  group('AuthUser', () {
    test('fromJson parses full payload', () {
      final user = AuthUser.fromJson({
        'user_id': 'u-1',
        'full_name': 'Kasun Perera',
        'phone': '+94771234567',
        'email': 'kasun@example.com',
        'role': 'ADMIN',
        'ai_credits': 3,
        'loyalty_points': 1450,
      });

      expect(user.userId, 'u-1');
      expect(user.fullName, 'Kasun Perera');
      expect(user.phone, '+94771234567');
      expect(user.email, 'kasun@example.com');
      expect(user.role, 'ADMIN');
      expect(user.aiCredits, 3);
      expect(user.loyaltyPoints, 1450);
    });

    test('fromJson uses safe defaults when fields are missing', () {
      final user = AuthUser.fromJson(const {});
      expect(user.userId, '');
      expect(user.fullName, '');
      expect(user.phone, '');
      expect(user.email, '');
      expect(user.role, 'CUSTOMER');
      expect(user.aiCredits, 0);
      expect(user.loyaltyPoints, 0);
    });

    test('fromJson coerces numeric ai_credits and loyalty_points', () {
      final user = AuthUser.fromJson({
        'user_id': 'u-2',
        'full_name': 'Nimali',
        'role': 'CUSTOMER',
        'ai_credits': 2.0,
        'loyalty_points': 500.0,
      });

      expect(user.aiCredits, 2);
      expect(user.loyaltyPoints, 500);
    });

    test('firstName returns first token of full name', () {
      final user = AuthUser.fromJson({
        'full_name': 'Kasun Perera',
      });
      expect(user.firstName, 'Kasun');
    });

    test('firstName handles single-word names', () {
      final user = AuthUser.fromJson({
        'full_name': 'Kasun',
      });
      expect(user.firstName, 'Kasun');
    });

    test('firstName falls back to there for empty name', () {
      final user = AuthUser.fromJson({
        'full_name': '   ',
      });
      expect(user.firstName, 'there');
    });
  });

  group('RegisterDraft', () {
    test('toJson emits snake_case fields for backend', () {
      const draft = RegisterDraft(
        fullName: 'Kasun Perera',
        phone: '+94771234567',
        email: 'kasun@example.com',
        gender: Gender.male,
        city: 'Belihuloya',
        password: 'Password123!',
      );

      final json = draft.toJson();
      expect(json['full_name'], 'Kasun Perera');
      expect(json['phone'], '+94771234567');
      expect(json['email'], 'kasun@example.com');
      expect(json['gender'], 'MALE');
      expect(json['city_location'], 'Belihuloya');
      expect(json['password'], 'Password123!');
    });
  });
}