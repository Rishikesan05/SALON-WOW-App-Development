import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_appointments/data/admin_appointment_models.dart';
import 'package:salon_wow/features/admin_appointments/presentation/widgets/admin_appointment_widgets.dart';

AdminAppointment _appointment({
  required DateTime start,
  required DateTime end,
}) {
  return AdminAppointment(
    appointmentId: 'WOW-12345',
    customerId: 'u-1',
    customerGender: AdminGender.male,
    stylistId: 'st-1',
    bookingDate: DateTime(start.year, start.month, start.day),
    startTime: start,
    endTime: end,
    status: AdminAppointmentStatus.confirmed,
    totalAmount: 2500,
    paymentType: AdminPaymentType.cash,
    pointsToAward: 50,
  );
}

void main() {
  group('formatAdminDate', () {
    test('formats date with weekday, day, month and year', () {
      // September 24, 2026 is a Thursday.
      expect(formatAdminDate(DateTime(2026, 9, 24)), 'Thu, 24 Sep 2026');
      // December 27, 2026 is a Sunday.
      expect(formatAdminDate(DateTime(2026, 12, 27)), 'Sun, 27 Dec 2026');
    });

    test('formats January date correctly', () {
      expect(formatAdminDate(DateTime(2026, 1, 1)), contains('Jan 2026'));
    });
  });

  group('formatAdminTime', () {
    test('formats morning times as AM', () {
      expect(formatAdminTime(DateTime(2026, 9, 24, 9, 30)), '09:30 AM');
      expect(formatAdminTime(DateTime(2026, 9, 24, 0, 0)), '12:00 AM');
    });

    test('formats afternoon and evening times as PM', () {
      expect(formatAdminTime(DateTime(2026, 9, 24, 15, 45)), '03:45 PM');
      expect(formatAdminTime(DateTime(2026, 9, 24, 12, 0)), '12:00 PM');
      expect(formatAdminTime(DateTime(2026, 9, 24, 23, 59)), '11:59 PM');
    });
  });

  group('formatAdminAppointmentSlot', () {
    test('same-day appointment includes date and both times', () {
      final appointment = _appointment(
        start: DateTime(2026, 9, 24, 9, 30),
        end: DateTime(2026, 9, 24, 10, 15),
      );

      final result = formatAdminAppointmentSlot(appointment);
      expect(result, contains('Thu, 24 Sep 2026'));
      expect(result, contains('09:30 AM'));
      expect(result, contains('10:15 AM'));
    });

    test('cross-day appointment includes both dates without times', () {
      final appointment = _appointment(
        start: DateTime(2026, 9, 24, 9, 30),
        end: DateTime(2026, 9, 25, 10, 15),
      );

      final result = formatAdminAppointmentSlot(appointment);
      expect(result, contains('24 Sep 2026'));
      expect(result, contains('25 Sep 2026'));
      expect(result, isNot(contains('09:30 AM')));
    });
  });
}