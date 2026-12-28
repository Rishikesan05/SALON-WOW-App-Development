import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

void main() {
  group('QA — ServiceQuery serialization & equality', () {
    test('omits empty or whitespace-only filters', () {
      const q = ServiceQuery(stylistId: '  ', search: '   ');
      expect(q.toQueryParams(), isEmpty);
    });

    test('serializes all provided filters matching backend ServicesQueryDto', () {
      const q = ServiceQuery(
        category: ServiceCategory.men,
        stylistId: ' st-1 ',
        isActive: true,
        search: ' fade ',
      );
      expect(q.toQueryParams(), {
        'category': 'MEN',
        'stylist_id': 'st-1',
        'is_active': 'true',
        'search': 'fade',
      });
    });

    test('implements symmetric equality and matching hashCode', () {
      const a = ServiceQuery(category: ServiceCategory.kids, isActive: false);
      const b = ServiceQuery(category: ServiceCategory.kids, isActive: false);
      const c = ServiceQuery(category: ServiceCategory.kids, isActive: true);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });
}
