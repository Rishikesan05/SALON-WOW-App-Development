import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_profile/data/admin_profile_models.dart';

void main() {
  group('QA — SalonSettingsModel parsing & update payload', () {
    test('normalizes ISO opening times and parses string coordinates', () {
      final model = SalonSettingsModel.fromJson({
        'salonId': 'sal-1',
        'name': 'Salon WOW',
        'phone': '+94771234567',
        'address': 'Pambahinna',
        'city': 'Belihuloya',
        'latitude': '6.7123',
        'longitude': 80.7891,
        'opens_at': '1970-01-01T09:05:00.000Z',
        'closes_at': '19:00:00',
        'google_rating': '4.8',
        'google_review_count': '199',
      });
      expect(model.opensAt, '09:05');
      expect(model.closesAt, '19:00');
      expect(model.latitude, 6.7123);
      expect(model.longitude, 80.7891);
      expect(model.googleRating, 4.8);
      expect(model.googleReviewCount, 199);

      final payload = model.toUpdateJson();
      expect(payload['latitude'], 6.7123);
      expect(payload['longitude'], 80.7891);
    });

    test('toUpdateJson omits null coordinates and trims text fields', () {
      const model = SalonSettingsModel(
        salonId: 'sal-1',
        name: '  Salon WOW  ',
        phone: ' +94771234567 ',
        address: ' Main St ',
        city: ' Belihuloya ',
        opensAt: ' 09:00 ',
        closesAt: ' 19:00 ',
      );
      final json = model.toUpdateJson();
      expect(json['name'], 'Salon WOW');
      expect(json.containsKey('latitude'), isFalse);
      expect(json.containsKey('longitude'), isFalse);
    });
  });
}
