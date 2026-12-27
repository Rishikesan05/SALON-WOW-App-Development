import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

void main() {
  group('ServiceCategory', () {
    test('apiValue and label mapping', () {
      expect(ServiceCategory.men.apiValue, 'MEN');
      expect(ServiceCategory.women.apiValue, 'WOMEN');
      expect(ServiceCategory.kids.apiValue, 'KIDS');
      expect(ServiceCategory.unisex.apiValue, 'UNISEX');
      expect(ServiceCategory.men.label, 'Men');
      expect(ServiceCategory.women.label, 'Women');
      expect(ServiceCategory.kids.label, 'Kids');
      expect(ServiceCategory.unisex.label, 'Unisex');
    });

    test('fromApiValue is case-insensitive and falls back to unisex', () {
      expect(ServiceCategory.fromApiValue('men'), ServiceCategory.men);
      expect(ServiceCategory.fromApiValue(' WOMEN '), ServiceCategory.women);
      expect(ServiceCategory.fromApiValue('KIDS'), ServiceCategory.kids);
      expect(ServiceCategory.fromApiValue('nope'), ServiceCategory.unisex);
      expect(ServiceCategory.fromApiValue(null), ServiceCategory.unisex);
    });
  });

  group('ServiceQuery', () {
    test('toQueryParams returns empty map for default query', () {
      const query = ServiceQuery();
      expect(query.toQueryParams(), isEmpty);
    });

    test('toQueryParams includes all set filters', () {
      const query = ServiceQuery(
        category: ServiceCategory.women,
        stylistId: '  st-1  ',
        isActive: true,
        search: '  waves  ',
      );

      expect(query.toQueryParams(), {
        'category': 'WOMEN',
        'stylist_id': 'st-1',
        'is_active': 'true',
        'search': 'waves',
      });
    });

    test('toQueryParams omits blank search and blank stylist', () {
      const query = ServiceQuery(
        stylistId: '   ',
        search: '   ',
        isActive: false,
      );

      expect(query.toQueryParams(), {
        'is_active': 'false',
      });
    });

    test('equality and hashCode are value-based', () {
      const a = ServiceQuery(
        category: ServiceCategory.men,
        isActive: true,
        search: 'cut',
      );
      const b = ServiceQuery(
        category: ServiceCategory.men,
        isActive: true,
        search: 'cut',
      );
      const c = ServiceQuery(
        category: ServiceCategory.women,
        isActive: true,
        search: 'cut',
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });
  });

  group('SalonService', () {
    test('fromJson parses nested stylist and string price', () {
      final service = SalonService.fromJson({
        'service_id': 'svc-1',
        'stylist_id': 'st-1',
        'category': 'WOMEN',
        'name': 'Botanical Styling & Waves',
        'description': '  Botanical wash and waves.  ',
        'price': '2500.50',
        'duration_minutes': 45,
        'points_reward': 60,
        'is_active': true,
        'stylist': {
          'stylist_id': 'st-1',
          'name': 'Elena Vance',
          'gender': 'FEMALE',
          'title': 'Master Stylist',
          'experience_years': 8,
        },
      });

      expect(service.serviceId, 'svc-1');
      expect(service.category, ServiceCategory.women);
      expect(service.name, 'Botanical Styling & Waves');
      expect(service.description, 'Botanical wash and waves.');
      expect(service.price, 2500.50);
      expect(service.durationMinutes, 45);
      expect(service.pointsReward, 60);
      expect(service.isActive, isTrue);
      expect(service.stylist?.name, 'Elena Vance');
      expect(service.stylist?.experienceYears, 8);
    });

    test('fromJson handles missing optional fields with safe defaults', () {
      final service = SalonService.fromJson({
        'service_id': 'svc-2',
        'stylist_id': 'st-2',
        'category': 'MEN',
        'name': 'Precision Cut',
        'price': 2000,
        'duration_minutes': 30,
      });

      expect(service.description, isNull);
      expect(service.pointsReward, 0);
      expect(service.isActive, isTrue);
      expect(service.stylist, isNull);
    });

    test('fromJson treats blank description as null', () {
      final service = SalonService.fromJson({
        'service_id': 'svc-3',
        'stylist_id': 'st-1',
        'category': 'KIDS',
        'name': 'Kids Cut',
        'description': '   ',
        'price': 900,
        'duration_minutes': 20,
      });

      expect(service.description, isNull);
    });
  });
}