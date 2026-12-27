import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_profile/data/admin_profile_models.dart';

void main() {
  group('SalonSettingsModel', () {
    test('fromJson parses full salon settings payload', () {
      final model = SalonSettingsModel.fromJson({
        'salon_id': 'salon-1',
        'name': 'Salon WOW Pambahinna',
        'phone': '+94771234567',
        'address': 'Pambahinna, Belihuloya',
        'city': 'Belihuloya',
        'latitude': '6.7891',
        'longitude': 80.8123,
        'established_year': 2020,
        'currency': 'LKR',
        'opens_at': '09:00:00',
        'closes_at': '19:00:00',
        'google_rating': '4.8',
        'google_review_count': 210,
      });

      expect(model.salonId, 'salon-1');
      expect(model.name, 'Salon WOW Pambahinna');
      expect(model.latitude, closeTo(6.7891, 0.0001));
      expect(model.longitude, closeTo(80.8123, 0.0001));
      expect(model.establishedYear, 2020);
      expect(model.opensAt, '09:00');
      expect(model.closesAt, '19:00');
      expect(model.googleRating, 4.8);
      expect(model.googleReviewCount, 210);
    });

    test('fromJson defaults when payload is empty', () {
      final model = SalonSettingsModel.fromJson(const {});

      expect(model.name, 'Salon WOW');
      expect(model.city, 'Belihuloya');
      expect(model.currency, 'LKR');
      expect(model.opensAt, '09:00');
      expect(model.closesAt, '19:00');
      expect(model.establishedYear, 2019);
      expect(model.googleRating, 4.9);
      expect(model.googleReviewCount, 184);
    });

    test('fromJson normalizes ISO time strings with T separator', () {
      final model = SalonSettingsModel.fromJson({
        'opens_at': '1970-01-01T08:30:00.000Z',
        'closes_at': '19:45:30',
      });

      expect(model.opensAt, '08:30');
      expect(model.closesAt, '19:45');
    });

    test('toUpdateJson emits trimmed editable fields only', () {
      const model = SalonSettingsModel(
        salonId: 'salon-1',
        name: '  Salon WOW  ',
        phone: '+94771234567',
        address: '  Pambahinna  ',
        city: 'Belihuloya',
        opensAt: '09:00',
        closesAt: '19:00',
      );

      final payload = model.toUpdateJson();
      expect(payload['name'], 'Salon WOW');
      expect(payload['address'], 'Pambahinna');
      expect(payload.containsKey('latitude'), isFalse);
      expect(payload.containsKey('longitude'), isFalse);
    });

    test('copyWith updates only provided fields', () {
      const base = SalonSettingsModel(
        salonId: 'salon-1',
        name: 'Salon WOW',
        phone: '+94771234567',
        address: 'Pambahinna',
        city: 'Belihuloya',
        opensAt: '09:00',
        closesAt: '19:00',
      );

      final updated = base.copyWith(
        name: 'Salon WOW New',
        opensAt: '08:30',
      );

      expect(updated.name, 'Salon WOW New');
      expect(updated.opensAt, '08:30');
      expect(updated.closesAt, '19:00');
      expect(updated.salonId, 'salon-1');
    });
  });

  group('SalonPolicyItem', () {
    test('copyWith updates provided fields', () {
      final base = SalonPolicyItem(
        id: 'policy-1',
        title: 'Cancellation',
        body: '24h notice',
        updatedAt: DateTime.utc(2026, 12, 1),
      );

      final updated = base.copyWith(
        body: '48h notice',
        updatedAt: DateTime.utc(2026, 12, 27),
      );

      expect(updated.id, 'policy-1');
      expect(updated.title, 'Cancellation');
      expect(updated.body, '48h notice');
      expect(updated.updatedAt, DateTime.utc(2026, 12, 27));
    });
  });
}