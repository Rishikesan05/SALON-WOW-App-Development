import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

void main() {
  group('QA — SalonService.fromJson & ServiceStylist', () {
    test('parses complete payload with string numeric values and embedded stylist', () {
      final svc = SalonService.fromJson({
        'service_id': 'svc-10',
        'stylist_id': 'st-1',
        'category': 'WOMEN',
        'name': 'Keratin Ritual',
        'description': '  Smooth & glossy finish  ',
        'price': '8500.75',
        'duration_minutes': '90',
        'points_reward': 85.0,
        'is_active': false,
        'stylist': {
          'stylist_id': 'st-1',
          'name': 'Mrs. Pubudu',
          'gender': 'FEMALE',
          'title': 'Lead Stylist',
          'experience_years': '10',
        },
      });

      expect(svc.category, ServiceCategory.women);
      expect(svc.description, 'Smooth & glossy finish');
      expect(svc.price, 8500.75);
      expect(svc.durationMinutes, 90);
      expect(svc.pointsReward, 85);
      expect(svc.isActive, isFalse);
      expect(svc.stylist?.experienceYears, 10);
    });

    test('treats blank description as null and defaults isActive to true', () {
      final svc = SalonService.fromJson({
        'description': '   ',
        'is_active': 'yes',
        'price': 'not-a-number',
      });
      expect(svc.description, isNull);
      expect(svc.isActive, isTrue);
      expect(svc.price, 0.0);
      expect(svc.stylist, isNull);
    });
  });
}
