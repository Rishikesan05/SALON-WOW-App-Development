import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notification_models.dart';

void main() {
  test('formatNotificationRelativeTime returns expected labels', () {
    final now = DateTime(2026, 12, 28, 12, 0);

    expect(
      formatNotificationRelativeTime(
        now.subtract(const Duration(seconds: 30)),
        now: now,
      ),
      'Just now',
    );
    expect(
      formatNotificationRelativeTime(
        now.subtract(const Duration(minutes: 5)),
        now: now,
      ),
      '5m ago',
    );
    expect(
      formatNotificationRelativeTime(
        now.subtract(const Duration(hours: 2)),
        now: now,
      ),
      '2h ago',
    );
    expect(
      formatNotificationRelativeTime(
        now.subtract(const Duration(days: 1)),
        now: now,
      ),
      'Yesterday',
    );
    expect(
      formatNotificationRelativeTime(
        now.subtract(const Duration(days: 3)),
        now: now,
      ),
      '3 days ago',
    );
    expect(
      formatNotificationRelativeTime(DateTime(2026, 12, 1, 9, 0), now: now),
      '2026-12-01',
    );
    expect(
      formatNotificationRelativeTime(
        now.add(const Duration(minutes: 5)),
        now: now,
      ),
      'Just now',
    );
  });

  test('CustomerNotificationFilter labels are set', () {
    expect(CustomerNotificationFilter.all.label, 'All');
    expect(CustomerNotificationFilter.unread.label, 'Unread');
  });
}