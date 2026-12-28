import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/schedule/data/schedule_block_models.dart';

void main() {
  group('QA — ScheduleBlockType keyword fallback detection', () {
    test('detects holiday keywords in title or reason', () {
      expect(ScheduleBlockType.fromBlock(title: 'Christmas Day'), ScheduleBlockType.holiday);
      expect(ScheduleBlockType.fromBlock(title: 'Salon Closure', reason: 'National day'), ScheduleBlockType.holiday);
      expect(ScheduleBlockType.fromBlock(title: 'Closed', reason: 'Public holiday'), ScheduleBlockType.holiday);
    });

    test('detects maintenance keywords', () {
      expect(ScheduleBlockType.fromBlock(title: 'Electrical Rewiring'), ScheduleBlockType.maintenance);
      expect(ScheduleBlockType.fromBlock(title: 'Sink Repair'), ScheduleBlockType.maintenance);
      expect(ScheduleBlockType.fromBlock(title: 'Interior Upgrade'), ScheduleBlockType.maintenance);
    });

    test('detects training keywords', () {
      expect(ScheduleBlockType.fromBlock(title: 'Colour Masterclass'), ScheduleBlockType.training);
      expect(ScheduleBlockType.fromBlock(title: 'Barber Workshop'), ScheduleBlockType.training);
    });

    test('defaults to personal when no keyword matches', () {
      expect(ScheduleBlockType.fromBlock(title: 'Dentist Visit'), ScheduleBlockType.personal);
      expect(ScheduleBlockType.fromBlock(title: ''), ScheduleBlockType.personal);
    });
  });
}
