import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';

void main() {
  group('CustomerProfile', () {
    test('fromJson parses user_id, name, phone and wow_points', () {
      final profile = CustomerProfile.fromJson({
        'user_id': 'u-9',
        'name': 'Kamal',
        'phone': '0711234567',
        'wow_points': 500,
      });

      expect(profile.id, 'u-9');
      expect(profile.name, 'Kamal');
      expect(profile.phone, '0711234567');
      expect(profile.wowPoints, 500);
    });

    test('fromJson parses email and completed_bookings when present', () {
      final profile = CustomerProfile.fromJson({
        'user_id': 'u-10',
        'name': 'Nimali',
        'phone': '0771234567',
        'email': 'nimali@example.com',
        'wow_points': 1450,
        'completed_bookings': 6,
      });

      expect(profile.email, 'nimali@example.com');
      expect(profile.wowPoints, 1450);
      expect(profile.completedBookings, 6);
    });

    test('constructor allows only name, phone and email', () {
      const profile = CustomerProfile(
        name: 'Kasun Perera',
        phone: '0771234567',
        email: 'kasun@example.com',
      );

      expect(profile.name, 'Kasun Perera');
      expect(profile.phone, '0771234567');
      expect(profile.email, 'kasun@example.com');
      expect(profile.wowPoints, 0);
      expect(profile.completedBookings, 0);
    });

    test('fromJson handles empty payload with safe defaults', () {
      final profile = CustomerProfile.fromJson(const {});

      expect(profile.name, isEmpty);
      expect(profile.phone, isEmpty);
      expect(profile.email, isEmpty);
      expect(profile.wowPoints, 0);
      expect(profile.completedBookings, 0);
    });

    test('fromJson accepts numeric string for wow_points', () {
      final profile = CustomerProfile.fromJson({
        'user_id': 'u-11',
        'name': 'Ruwani',
        'phone': '0710000000',
        'wow_points': '750',
      });

      expect(profile.wowPoints, 750);
    });
  });
}