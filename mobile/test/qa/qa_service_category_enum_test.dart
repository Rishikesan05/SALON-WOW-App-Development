import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

void main() {
  group('QA — ServiceCategory enum invariants', () {
    test('parses all categories case-insensitively and trims whitespace', () {
      expect(ServiceCategory.fromApiValue('MEN'), ServiceCategory.men);
      expect(ServiceCategory.fromApiValue('  women '), ServiceCategory.women);
      expect(ServiceCategory.fromApiValue('Kids'), ServiceCategory.kids);
      expect(ServiceCategory.fromApiValue('unisex'), ServiceCategory.unisex);
    });

    test('falls back to unisex for null, empty, or unrecognized API values', () {
      expect(ServiceCategory.fromApiValue(null), ServiceCategory.unisex);
      expect(ServiceCategory.fromApiValue(''), ServiceCategory.unisex);
      expect(ServiceCategory.fromApiValue('BRIDAL'), ServiceCategory.unisex);
    });

    test('all apiValues and labels are distinct', () {
      expect(ServiceCategory.values.map((e) => e.apiValue).toSet().length, 4);
      expect(ServiceCategory.values.map((e) => e.label).toSet().length, 4);
    });
  });
}
