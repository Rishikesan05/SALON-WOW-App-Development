import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/stylists/data/stylist_models.dart';

void main() {
  group('QA — StylistsQuery & StylistsException', () {
    test('builds empty map when no filters set and full map when both set', () {
      expect(const StylistsQuery().toQueryParams(), isEmpty);
      expect(
        const StylistsQuery(
          gender: StylistGender.female,
          status: StylistStatus.active,
        ).toQueryParams(),
        {'gender': 'FEMALE', 'status': 'ACTIVE'},
      );
    });

    test('value equality and hashCode hold for identical queries', () {
      const a = StylistsQuery(gender: StylistGender.male, status: StylistStatus.inactive);
      const b = StylistsQuery(gender: StylistGender.male, status: StylistStatus.inactive);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(const StylistsQuery(gender: StylistGender.male))));
    });

    test('StylistsException formats failure details cleanly', () {
      const ex = StylistsException(StylistsFailureType.network, 'Offline');
      expect(ex.toString(), contains('network'));
      expect(ex.toString(), contains('Offline'));
    });
  });
}
