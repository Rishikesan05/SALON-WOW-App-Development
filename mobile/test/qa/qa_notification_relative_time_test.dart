import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notification_models.dart';

void main() {
  group('QA — formatNotificationRelativeTime boundary matrix', () {
    final now = DateTime(2026, 12, 28, 12, 0, 0);

    test('returns Just now for future timestamps and <60 seconds ago', () {
      expect(formatNotificationRelativeTime(now.add(const Duration(minutes: 5)), now: now), 'Just now');
      expect(formatNotificationRelativeTime(now.subtract(const Duration(seconds: 59)), now: now), 'Just now');
    });

    test('formats minute, hour, yesterday, and day boundaries cleanly', () {
      expect(formatNotificationRelativeTime(now.subtract(const Duration(seconds: 60)), now: now), '1m ago');
      expect(formatNotificationRelativeTime(now.subtract(const Duration(minutes: 59)), now: now), '59m ago');
      expect(formatNotificationRelativeTime(now.subtract(const Duration(minutes: 60)), now: now), '1h ago');
      expect(formatNotificationRelativeTime(now.subtract(const Duration(hours: 23)), now: now), '23h ago');
      expect(formatNotificationRelativeTime(now.subtract(const Duration(days: 1)), now: now), 'Yesterday');
      expect(formatNotificationRelativeTime(now.subtract(const Duration(days: 6)), now: now), '6 days ago');
    });

    test('switches to ISO YYYY-MM-DD format at 7 days and beyond', () {
      expect(formatNotificationRelativeTime(now.subtract(const Duration(days: 7)), now: now), '2026-12-21');
      expect(formatNotificationRelativeTime(DateTime(2026, 1, 5, 12), now: now), '2026-01-05');
    });
  });
}
