import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';

void main() {
  group('QA — CustomerPreferences defaults & copyWith', () {
    test('exposes expected default settings', () {
      const prefs = CustomerPreferences();
      expect(prefs.language, 'English');
      expect(prefs.syncCalendar, isTrue);
      expect(prefs.appearance, 'Light (System)');
      expect(prefs.notificationsEnabled, isTrue);
      expect(prefs.appointmentReminders, isTrue);
      expect(prefs.offersPromotions, isFalse);
      expect(prefs.hairCareRituals, isTrue);
    });

    test('copyWith updates each toggle independently', () {
      const prefs = CustomerPreferences();
      final next = prefs.copyWith(
        language: 'Sinhala',
        syncCalendar: false,
        appearance: 'Dark',
        notificationsEnabled: false,
        appointmentReminders: false,
        offersPromotions: true,
        hairCareRituals: false,
      );
      expect(next.language, 'Sinhala');
      expect(next.syncCalendar, isFalse);
      expect(next.appearance, 'Dark');
      expect(next.notificationsEnabled, isFalse);
      expect(next.appointmentReminders, isFalse);
      expect(next.offersPromotions, isTrue);
      expect(next.hairCareRituals, isFalse);
    });
  });
}
