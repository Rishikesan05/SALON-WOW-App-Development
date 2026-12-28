import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/data/time_slot_model.dart';

void main() {
  group('TimeSlotStatus', () {
    test('apiValue and label mapping', () {
      expect(TimeSlotStatus.available.apiValue, 'AVAILABLE');
      expect(TimeSlotStatus.booked.apiValue, 'BOOKED');
      expect(TimeSlotStatus.blocked.apiValue, 'BLOCKED');
      expect(TimeSlotStatus.available.label, 'Available');
      expect(TimeSlotStatus.booked.label, 'Booked');
      expect(TimeSlotStatus.blocked.label, 'Blocked');
    });

    test('fromApi handles case and unknown values', () {
      expect(TimeSlotStatus.fromApi('booked'), TimeSlotStatus.booked);
      expect(TimeSlotStatus.fromApi(' BLOCKED '), TimeSlotStatus.blocked);
      expect(TimeSlotStatus.fromApi('invalid'), TimeSlotStatus.available);
      expect(TimeSlotStatus.fromApi(null), TimeSlotStatus.available);
    });
  });

  group('TimeSlot', () {
    test('fromJson parses a valid UTC available slot', () {
      final slot = TimeSlot.fromJson({
        'start_time': '2026-09-24T09:30:00.000Z',
        'end_time': '2026-09-24T10:00:00.000Z',
        'status': 'AVAILABLE',
      });

      expect(slot.startTimeIso, '2026-09-24T09:30:00.000Z');
      expect(slot.status, TimeSlotStatus.available);
      expect(slot.startTime.isUtc, isTrue);
      expect(
        slot.endTime.difference(slot.startTime),
        const Duration(minutes: 30),
      );
      expect(slot.isAvailable, isTrue);
      expect(slot.isBooked, isFalse);
      expect(slot.isBlocked, isFalse);
      expect(slot.blockTitle, isNull);
    });

    test('fromJson parses blocked status with block title', () {
      final slot = TimeSlot.fromJson({
        'start_time': '2026-09-24T13:00:00.000Z',
        'end_time': '2026-09-24T13:30:00.000Z',
        'status': 'BLOCKED',
        'block_title': 'Christmas Day closure',
      });

      expect(slot.status, TimeSlotStatus.blocked);
      expect(slot.isBlocked, isTrue);
      expect(slot.blockTitle, 'Christmas Day closure');
    });

    test('fromJson defaults when payload is empty', () {
      final slot = TimeSlot.fromJson(const {});
      expect(slot.status, TimeSlotStatus.available);
      expect(
        slot.endTime.difference(slot.startTime),
        const Duration(minutes: 30),
      );
    });

    test('toJson round-trips essential fields', () {
      final slot = TimeSlot.fromJson({
        'start_time': '2026-09-24T09:30:00.000Z',
        'end_time': '2026-09-24T10:00:00.000Z',
        'status': 'BOOKED',
      });

      final json = slot.toJson();
      expect(json['start_time'], '2026-09-24T09:30:00.000Z');
      expect(json['status'], 'BOOKED');
      expect(json.containsKey('block_title'), isFalse);
    });
  });
}