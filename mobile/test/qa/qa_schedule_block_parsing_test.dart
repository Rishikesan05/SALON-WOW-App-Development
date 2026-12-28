import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/schedule/data/schedule_block_models.dart';

void main() {
  group('QA — ScheduleBlock.fromJson, note & active/past status', () {
    test('strips [Type] prefix from note and extracts nested stylist fields', () {
      final futureEnd = DateTime.now().add(const Duration(days: 2));
      final block = ScheduleBlock.fromJson({
        'block_id': 'b-1',
        'salon_id': 'sal-1',
        'stylist_id': 'st-1',
        'title': 'Annual Leave',
        'reason': '[Personal] Visiting Kandy  ',
        'start_time': DateTime.now().toUtc().toIso8601String(),
        'end_time': futureEnd.toUtc().toIso8601String(),
        'is_full_day': true,
        'stylist': {'name': 'Mr. Pubudu', 'gender': 'MALE'},
      });

      expect(block.type, ScheduleBlockType.personal);
      expect(block.note, 'Visiting Kandy');
      expect(block.isFullDay, isTrue);
      expect(block.stylistName, 'Mr. Pubudu');
      expect(block.stylistGender, 'MALE');
      expect(block.isActive, isTrue);
      expect(block.isPast, isFalse);
    });

    test('marks blocks whose endTime is in the past as inactive/past', () {
      final block = ScheduleBlock.fromJson({
        'title': 'Old Closure',
        'end_time': DateTime.now().subtract(const Duration(hours: 1)).toUtc().toIso8601String(),
      });
      expect(block.isActive, isFalse);
      expect(block.isPast, isTrue);
      expect(block.note, '');
    });

    test('ScheduleException formats type and message', () {
      const ex = ScheduleException(ScheduleFailureType.validation, 'Invalid range');
      expect(ex.toString(), contains('validation'));
      expect(ex.toString(), contains('Invalid range'));
    });
  });
}
