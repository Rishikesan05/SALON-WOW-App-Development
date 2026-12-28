import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notification_models.dart';

void main() {
  group('QA — CustomerNotificationType & filter tab enums', () {
    test('maps API types case-insensitively and defaults unknown values to booking', () {
      expect(CustomerNotificationType.fromApi('OFFER'), CustomerNotificationType.offer);
      expect(CustomerNotificationType.fromApi(' points '), CustomerNotificationType.points);
      expect(CustomerNotificationType.fromApi('System'), CustomerNotificationType.system);
      expect(CustomerNotificationType.fromApi('BOOKING'), CustomerNotificationType.booking);
      expect(CustomerNotificationType.fromApi(null), CustomerNotificationType.booking);
      expect(CustomerNotificationType.fromApi('OTHER'), CustomerNotificationType.booking);
    });

    test('filter enum exposes All and Unread labels', () {
      expect(CustomerNotificationFilter.all.label, 'All');
      expect(CustomerNotificationFilter.unread.label, 'Unread');
    });
  });
}
