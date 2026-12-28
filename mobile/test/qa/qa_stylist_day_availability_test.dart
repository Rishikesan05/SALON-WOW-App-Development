import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';

void main() {
  group('QA — StylistDayAvailability.fromJson', () {
    test('separates morning and afternoon slots and filters non-Map entries', () {
      final availability = StylistDayAvailability.fromJson({
        'stylist_id': 'st-1',
        'stylist_name': 'Mr. Pubudu',
        'stylist_gender': 'MALE',
        'date': '2026-12-28',
        'duration_minutes': 45,
        'slots': [
          {
            'start_time': '2026-12-28T04:00:00Z', // 09:30 AM
            'end_time': '2026-12-28T04:45:00Z',
            'status': 'AVAILABLE',
          },
          'malformed-entry',
          null,
          {
            'start_time': '2026-12-28T08:30:00Z', // 02:00 PM
            'end_time': '2026-12-28T09:15:00Z',
            'status': 'BLOCKED',
            'block_title': 'Lunch Break',
          },
        ],
      });

      expect(availability.stylistId, 'st-1');
      expect(availability.durationMinutes, 45);
      expect(availability.slots.length, 2);
      expect(availability.morningSlots.length, 1);
      expect(availability.afternoonSlots.length, 1);
      expect(availability.afternoonSlots.first.blockTitle, 'Lunch Break');
    });

    test('defaults durationMinutes to 30 and slots to empty when absent', () {
      final availability = StylistDayAvailability.fromJson(const {});
      expect(availability.durationMinutes, 30);
      expect(availability.stylistGender, 'FEMALE');
      expect(availability.slots, isEmpty);
      expect(availability.morningSlots, isEmpty);
      expect(availability.afternoonSlots, isEmpty);
    });
  });
}
