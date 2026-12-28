import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';

void main() {
  group('QA — Asia/Colombo (+05:30) timezone conversion', () {
    test('adds +05:30 offset accurately during daytime hours', () {
      final utc = DateTime.utc(2026, 12, 28, 5, 0);
      final wall = toColomboWallTime(utc);
      expect(wall.hour, 10);
      expect(wall.minute, 30);
      expect(formatColomboTime12h(utc), '10:30 AM');
    });

    test('rolls over date across midnight boundary (18:30 UTC -> 00:00 next day)', () {
      final utc = DateTime.utc(2026, 12, 28, 18, 30);
      final wall = toColomboWallTime(utc);
      expect(wall.day, 29);
      expect(wall.hour, 0);
      expect(wall.minute, 0);
      expect(formatColomboTime12h(utc), '12:00 AM');
    });

    test('rolls over year boundary (Dec 31 20:00 UTC -> Jan 1 01:30)', () {
      final utc = DateTime.utc(2026, 12, 31, 20, 0);
      final wall = toColomboWallTime(utc);
      expect(wall.year, 2027);
      expect(wall.month, 1);
      expect(wall.day, 1);
      expect(wall.hour, 1);
      expect(wall.minute, 30);
    });

    test('formats noon as 12:00 PM and afternoon correctly', () {
      expect(formatColomboTime12h(DateTime.utc(2026, 6, 1, 6, 30)), '12:00 PM');
      expect(formatColomboTime12h(DateTime.utc(2026, 6, 1, 7, 45)), '01:15 PM');
      expect(formatColomboTime12h(DateTime.utc(2026, 6, 1, 13, 30)), '07:00 PM');
    });

    test('handles leap year Feb 28 -> Feb 29 rollover', () {
      final utc = DateTime.utc(2028, 2, 28, 19, 0);
      final wall = toColomboWallTime(utc);
      expect(wall.month, 2);
      expect(wall.day, 29);
      expect(wall.hour, 0);
      expect(wall.minute, 30);
    });
  });
}
