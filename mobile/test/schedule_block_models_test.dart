import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/schedule/data/schedule_block_models.dart';

ScheduleBlock _block({
  required String title,
  String? reason,
  required DateTime start,
  required DateTime end,
  bool isFullDay = false,
}) {
  return ScheduleBlock(
    blockId: 'block-1',
    salonId: 'salon-1',
    title: title,
    reason: reason,
    startTime: start,
    endTime: end,
    isFullDay: isFullDay,
  );
}

void main() {
  group('ScheduleBlockType', () {
    test('labels are set', () {
      expect(ScheduleBlockType.holiday.label, 'Holiday');
      expect(ScheduleBlockType.maintenance.label, 'Maintenance');
      expect(ScheduleBlockType.training.label, 'Training');
      expect(ScheduleBlockType.personal.label, 'Personal');
    });

    test('fromBlock reads persisted [Type] tag from reason', () {
      expect(
        ScheduleBlockType.fromBlock(
          title: 'Any title',
          reason: '[Holiday] Public holiday',
        ),
        ScheduleBlockType.holiday,
      );
      expect(
        ScheduleBlockType.fromBlock(
          title: 'Any title',
          reason: '[Training] Staff masterclass',
        ),
        ScheduleBlockType.training,
      );
    });

    test('fromBlock falls back to keyword detection', () {
      expect(
        ScheduleBlockType.fromBlock(
          title: 'Christmas Day closure',
          reason: 'Public holiday',
        ),
        ScheduleBlockType.holiday,
      );
      expect(
        ScheduleBlockType.fromBlock(
          title: 'Electrical rewiring',
          reason: 'Lighting upgrade',
        ),
        ScheduleBlockType.maintenance,
      );
      expect(
        ScheduleBlockType.fromBlock(
          title: 'Staff workshop',
          reason: 'Botanical treatment masterclass',
        ),
        ScheduleBlockType.training,
      );
      expect(
        ScheduleBlockType.fromBlock(
          title: 'Personal leave',
          reason: 'Family event',
        ),
        ScheduleBlockType.personal,
      );
    });
  });

  group('ScheduleBlock', () {
    test('type getter uses title and reason', () {
      final block = _block(
        title: 'Christmas Day closure',
        reason: '[Holiday] Public holiday',
        start: DateTime(2026, 12, 25, 0, 0),
        end: DateTime(2026, 12, 25, 23, 59),
        isFullDay: true,
      );

      expect(block.type, ScheduleBlockType.holiday);
    });

    test('note strips the leading [Type] prefix', () {
      final block = _block(
        title: 'Christmas Day closure',
        reason: '[Holiday] Public holiday',
        start: DateTime(2026, 12, 25),
        end: DateTime(2026, 12, 26),
      );

      expect(block.note, 'Public holiday');
    });

    test('note returns empty string when reason is null', () {
      final block = _block(
        title: 'Maintenance',
        reason: null,
        start: DateTime(2026, 12, 25),
        end: DateTime(2026, 12, 26),
      );

      expect(block.note, '');
    });

    test('isActive and isPast reflect endTime relative to now', () {
      final now = DateTime.now();
      final future = _block(
        title: 'Future block',
        start: now.add(const Duration(days: 1)),
        end: now.add(const Duration(days: 2)),
      );
      final past = _block(
        title: 'Past block',
        start: now.subtract(const Duration(days: 2)),
        end: now.subtract(const Duration(days: 1)),
      );

      expect(future.isActive, isTrue);
      expect(future.isPast, isFalse);
      expect(past.isActive, isFalse);
      expect(past.isPast, isTrue);
    });

    test('fromJson parses nested stylist and timestamps', () {
      final block = ScheduleBlock.fromJson({
        'block_id': 'block-2',
        'salon_id': 'salon-1',
        'stylist_id': 'st-1',
        'title': 'Electrical rewiring',
        'reason': '[Maintenance] Lighting upgrade',
        'start_time': '2026-12-27T13:00:00.000Z',
        'end_time': '2026-12-27T17:00:00.000Z',
        'is_full_day': false,
        'stylist': {
          'stylist_id': 'st-1',
          'name': 'Kavinda Silva',
          'gender': 'MALE',
        },
      });

      expect(block.blockId, 'block-2');
      expect(block.salonId, 'salon-1');
      expect(block.stylistId, 'st-1');
      expect(block.title, 'Electrical rewiring');
      expect(block.isFullDay, isFalse);
      expect(block.stylistName, 'Kavinda Silva');
      expect(block.stylistGender, 'MALE');
      expect(block.type, ScheduleBlockType.maintenance);
    });
  });
}