import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/schedule/data/schedule_block_models.dart';

void main() {
  group('QA — ScheduleBlockType explicit [Tag] precedence', () {
    test('explicit bracketed tags override conflicting title keywords', () {
      expect(
        ScheduleBlockType.fromBlock(title: 'Holiday closure', reason: '[Training] Team seminar'),
        ScheduleBlockType.training,
      );
      expect(
        ScheduleBlockType.fromBlock(title: 'Workshop', reason: '[Maintenance] AC service'),
        ScheduleBlockType.maintenance,
      );
      expect(
        ScheduleBlockType.fromBlock(title: 'Repair', reason: '[Personal] Family leave'),
        ScheduleBlockType.personal,
      );
      expect(
        ScheduleBlockType.fromBlock(title: 'Rewiring', reason: '  [holiday] Poya day'),
        ScheduleBlockType.holiday,
      );
    });

    test('unknown bracketed tag falls through to keyword matching', () {
      expect(
        ScheduleBlockType.fromBlock(title: 'Annual Workshop', reason: '[Custom] Staff training'),
        ScheduleBlockType.training,
      );
    });
  });
}
