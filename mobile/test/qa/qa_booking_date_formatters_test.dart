import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';

void main() {
  group('QA — Booking date formatters', () {
    test('formatBookingDateYmd pads single-digit month and day with leading zeros', () {
      expect(formatBookingDateYmd(DateTime(2026, 1, 5)), '2026-01-05');
      expect(formatBookingDateYmd(DateTime(2026, 12, 28)), '2026-12-28');
      expect(formatBookingDateYmd(DateTime(999, 3, 9)), '0999-03-09');
    });

    test('formatMonthYearHeader renders all 12 calendar months properly', () {
      const expected = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December',
      ];
      for (var m = 1; m <= 12; m++) {
        expect(formatMonthYearHeader(DateTime(2026, m, 1)), '${expected[m - 1]} 2026');
      }
    });

    test('formatShortDayMonth and formatFullAppointmentDate format weekday, day, month, year', () {
      // 2026-12-28 is a Monday
      final monday = DateTime(2026, 12, 28);
      expect(formatShortDayMonth(monday), 'Mon, 28 Dec');
      expect(formatFullAppointmentDate(monday), 'Mon, 28 Dec 2026');

      // 2026-10-24 is a Saturday
      final saturday = DateTime(2026, 10, 24);
      expect(formatShortDayMonth(saturday), 'Sat, 24 Oct');
      expect(formatFullAppointmentDate(saturday), 'Sat, 24 Oct 2026');
    });
  });
}
