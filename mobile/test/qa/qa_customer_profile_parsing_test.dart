import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';

void main() {
  group('QA — CustomerProfile.fromJson & derived tier thresholds', () {
    test('unwraps nested data map and prefers explicit tier over derived tier', () {
      final profile = CustomerProfile.fromJson({
        'data': {
          'user_id': 'u-5',
          'full_name': 'Dilani Perera',
          'phone_number': '+94771234567',
          'email': 'dilani.perera@gmail.com',
          'city': 'Ratnapura',
          'gender': 'Female',
          'loyalty_tier': 'GOLD',
          'wow_points': 1200,
          'ai_credits': 4,
          'completed_bookings': 9,
          'profile_image': 'https://example.com/a.jpg',
        },
      });
      expect(profile.id, 'u-5');
      expect(profile.name, 'Dilani Perera');
      expect(profile.phone, '+94771234567');
      expect(profile.location, 'Ratnapura');
      expect(profile.tier, 'GOLD');
      expect(profile.avatarUrl, 'https://example.com/a.jpg');
      expect(profile.aiCredits, 4);
      expect(profile.completedBookings, 9);
    });

    test('derives Silver/Gold/Black tier from wow_points when tier is omitted', () {
      expect(CustomerProfile.fromJson({'wow_points': 100}).tier, 'Silver Member');
      expect(CustomerProfile.fromJson({'wow_points': 500}).tier, 'Gold Member');
      expect(CustomerProfile.fromJson({'wow_points': 1000}).tier, 'Black Tier');
    });

    test('applies safe defaults on empty map', () {
      final p = CustomerProfile.fromJson(const {});
      expect(p.location, 'Pambahinna, Belihuloya');
      expect(p.aiCredits, 2);
      expect(p.wowPoints, 0);
    });
  });
}
