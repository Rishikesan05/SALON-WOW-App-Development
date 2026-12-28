import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';

void main() {
  group('QA — CustomerProfile.initials & copyWith', () {
    test('computes initials for empty, single-word, and multi-word names', () {
      expect(const CustomerProfile(name: '').initials, 'SW');
      expect(const CustomerProfile(name: '   ').initials, 'SW');
      expect(const CustomerProfile(name: 'Kasun').initials, 'K');
      expect(const CustomerProfile(name: 'Dilani Perera').initials, 'DP');
      expect(const CustomerProfile(name: 'A B C').initials, 'AC');
    });

    test('copyWith updates targeted fields while preserving id and untouched properties', () {
      const original = CustomerProfile(
        id: 'u-1',
        name: 'Kasun',
        phone: '+94771234567',
        email: 'kasun@gmail.com',
        wowPoints: 200,
        aiCredits: 2,
      );
      final updated = original.copyWith(name: 'Kasun Silva', wowPoints: 650, aiCredits: 1);
      expect(updated.id, 'u-1');
      expect(updated.name, 'Kasun Silva');
      expect(updated.email, 'kasun@gmail.com');
      expect(updated.wowPoints, 650);
      expect(updated.aiCredits, 1);
    });

    test('CustomerProfileException preserves error message', () {
      const ex = CustomerProfileException('Update failed');
      expect(ex.toString(), 'Update failed');
    });
  });
}
