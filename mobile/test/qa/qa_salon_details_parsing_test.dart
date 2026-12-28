import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/ai_recommend/data/ai_recommend_models.dart';

void main() {
  group('QA — SalonDetails.fromJson clock normalization & defaults', () {
    test('normalizes ISO and HH:mm:ss opening/closing times and nested data', () {
      final details = SalonDetails.fromJson({
        'data': {
          'salon_name': 'Salon WOW Pambahinna',
          'address': 'Pambahinna Junction',
          'city': 'Belihuloya',
          'contact': '+94771234567',
          'google_rating': '4.9',
          'google_review_count': '210',
          'established_year': 2020,
          'opens_at': '1970-01-01T09:00:00.000Z',
          'closes_at': '19:30:00',
          'opening_hours': {'Mon': '09:00 - 19:30'},
          'maps_url': 'https://maps.google.com/?q=pambahinna',
        },
      });
      expect(details.name, 'Salon WOW Pambahinna');
      expect(details.phone, '+94771234567');
      expect(details.reviewCount, 210);
      expect(details.establishedYear, 2020);
      expect(details.opensAt, '09:00');
      expect(details.closesAt, '19:30');
      expect(details.openingHours['Mon'], '09:00 - 19:30');
      expect(details.mapUrl, contains('pambahinna'));
    });

    test('applies safe defaults on empty payload', () {
      final details = SalonDetails.fromJson(const {});
      expect(details.name, 'Salon WOW');
      expect(details.city, 'Belihuloya');
      expect(details.opensAt, '09:00');
      expect(details.closesAt, '19:00');
      expect(details.openingHours, isEmpty);
    });
  });
}
