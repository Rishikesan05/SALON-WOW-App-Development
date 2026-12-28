import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';

void main() {
  group('QA — SlotAvailabilityStatus & BookingTimeSlot', () {
    test('parses API status values case-insensitively with available fallback', () {
      expect(SlotAvailabilityStatus.fromApi('BOOKED'), SlotAvailabilityStatus.booked);
      expect(SlotAvailabilityStatus.fromApi('  blocked  '), SlotAvailabilityStatus.blocked);
      expect(SlotAvailabilityStatus.fromApi('AVAILABLE'), SlotAvailabilityStatus.available);
      expect(SlotAvailabilityStatus.fromApi('UNKNOWN'), SlotAvailabilityStatus.available);
      expect(SlotAvailabilityStatus.fromApi(null), SlotAvailabilityStatus.available);
    });

    test('distinguishes morning vs afternoon slots using Colombo local time', () {
      final morning = BookingTimeSlot.fromJson({
        'start_time': '2026-12-28T06:29:00Z', // 11:59 AM Colombo
        'end_time': '2026-12-28T06:59:00Z',
        'status': 'AVAILABLE',
      });
      final noon = BookingTimeSlot.fromJson({
        'start_time': '2026-12-28T06:30:00Z', // 12:00 PM Colombo
        'end_time': '2026-12-28T07:00:00Z',
        'status': 'BOOKED',
      });

      expect(morning.isMorning, isTrue);
      expect(morning.isAvailable, isTrue);
      expect(morning.label, '11:59 AM');

      expect(noon.isMorning, isFalse);
      expect(noon.isAvailable, isFalse);
      expect(noon.label, '12:00 PM');
    });

    test('handles empty JSON gracefully by producing valid fallback timestamps', () {
      final slot = BookingTimeSlot.fromJson(const {});
      expect(slot.status, SlotAvailabilityStatus.available);
      expect(slot.endTime.difference(slot.startTime).inMinutes, 30);
      expect(slot.startTimeIso, isNotEmpty);
      expect(slot.endTimeIso, isNotEmpty);
    });
  });
}
