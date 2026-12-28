import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';

void main() {
  group('QA — Gender enum invariants', () {
    test('contains exactly MALE and FEMALE values with unique apiValues and labels', () {
      expect(Gender.values.length, 2);
      expect(Gender.values.map((g) => g.apiValue).toSet().length, 2);
      expect(Gender.values.map((g) => g.label).toSet().length, 2);
    });

    test('matches backend Prisma enum serialization', () {
      expect(Gender.male.apiValue, 'MALE');
      expect(Gender.male.label, 'Male');
      expect(Gender.female.apiValue, 'FEMALE');
      expect(Gender.female.label, 'Female');
    });
  });
}
