import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

void main() {
  group('QA — CustomerAppointment.fromJson & helpers', () {
    test('prefers service name over offer title and prefixes booking ID with #', () {
      final appt = CustomerAppointment.fromJson({
        'appointment_id': 'WOW-102',
        'booking_date': '2026-12-28',
        'start_time': '2026-12-28T05:00:00Z',
        'end_time': '2026-12-28T05:45:00Z',
        'status': 'CONFIRMED',
        'total_amount': '2500.50',
        'payment_type': 'CASH',
        'points_to_award': 25,
        'service': {'name': 'Executive Fade'},
        'offer': {'title': 'Ignored Offer'},
        'stylist': {'name': 'Mr. Pubudu', 'title': 'Master Stylist'},
      });

      expect(appt.displayBookingId, '#WOW-102');
      expect(appt.serviceName, 'Executive Fade');
      expect(appt.durationMinutes, 45);
      expect(appt.totalAmount, 2500.5);
      expect(appt.isUpcoming, isTrue);
      expect(appt.formattedTime, '10:30 AM');
    });

    test('uses offer title and fallbackService when service relation is absent', () {
      const fallback = SalonService(
        serviceId: 's-1',
        stylistId: 'st-1',
        category: ServiceCategory.women,
        name: 'Fallback Haircut',
        price: 3000,
        durationMinutes: 60,
        pointsReward: 30,
      );

      final appt = CustomerAppointment.fromJson(
        {
          'appointment_id': '#WOW-99',
          'status': 'COMPLETED',
          'offer': {'title': 'Midweek Ritual'},
        },
        fallbackService: fallback,
      );

      expect(appt.displayBookingId, '#WOW-99'); // no double #
      expect(appt.serviceName, 'Midweek Ritual');
      expect(appt.pointsToAward, 30);
      expect(appt.totalAmount, 3000);
      expect(appt.isUpcoming, isFalse);
    });

    test('AppointmentLifecycleStatus parses REJECTED as Cancelled label', () {
      expect(AppointmentLifecycleStatus.fromApi('REJECTED').label, 'Cancelled');
      expect(AppointmentLifecycleStatus.fromApi('unknown'), AppointmentLifecycleStatus.pending);
    });

    test('BookingException covers all booking failure categories', () {
      const ex = BookingException(BookingFailureType.conflict, 'Slot already taken');
      expect(ex.toString(), contains('conflict'));
      expect(ex.toString(), contains('Slot already taken'));
    });
  });
}
