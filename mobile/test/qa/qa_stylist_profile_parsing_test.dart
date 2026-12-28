import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/stylists/data/stylist_models.dart';

void main() {
  group('QA — StylistGender, StylistStatus & StylistProfile', () {
    test('parses gender and status enums with safe fallbacks', () {
      expect(StylistGender.fromApiValue('male'), StylistGender.male);
      expect(StylistGender.fromApiValue('UNKNOWN'), StylistGender.female);
      expect(StylistStatus.fromApiValue('INACTIVE'), StylistStatus.inactive);
      expect(StylistStatus.inactive.label, 'On Leave');
      expect(StylistStatus.fromApiValue(null), StylistStatus.active);
    });

    test('computes initials for empty, single-word, and multi-word names', () {
      expect(StylistProfile.fromJson({'name': ''}).initials, '?');
      expect(StylistProfile.fromJson({'name': '   '}).initials, '?');
      expect(StylistProfile.fromJson({'name': 'Kavinda'}).initials, 'K');
      expect(StylistProfile.fromJson({'name': 'Mr. Pubudu Silva'}).initials, 'MS');
    });

    test('coerces string/double experience_years cleanly', () {
      expect(StylistProfile.fromJson({'experience_years': '12'}).experienceYears, 12);
      expect(StylistProfile.fromJson({'experience_years': 5.9}).experienceYears, 5);
      expect(StylistProfile.fromJson({'experience_years': 'bad'}).experienceYears, 0);
    });
  });
}
