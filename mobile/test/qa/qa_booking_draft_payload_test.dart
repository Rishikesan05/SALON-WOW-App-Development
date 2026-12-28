import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/booking/data/appointment_model.dart';
import 'package:salon_wow/features/booking/data/booking_draft_model.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';
import 'package:salon_wow/features/booking/data/stylist_model.dart';
import 'package:salon_wow/features/booking/data/time_slot_model.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

void main() {
  const sampleService = SalonService(
    serviceId: 'svc-1',
    stylistId: 'st-1',
    category: ServiceCategory.men,
    name: 'Classic Fade',
    price: 2000,
    durationMinutes: 30,
  );
  const sampleStylist = Stylist(
    stylistId: 'st-1',
    name: 'Mr. Pubudu',
    gender: 'MALE',
    title: 'Master Barber',
    specialization: 'Fades',
    experienceYears: 8,
  );
  final sampleSlot = TimeSlot(
    startTimeIso: '2026-12-28T05:00:00.000Z',
    endTimeIso: '2026-12-28T05:30:00.000Z',
    startTime: DateTime.utc(2026, 12, 28, 5, 0),
    endTime: DateTime.utc(2026, 12, 28, 5, 30),
    status: TimeSlotStatus.available,
  );

  group('QA — BookingDraft & BookingFlowDraft payload contracts', () {
    test('BookingDraft.toCreateJson emits required backend keys', () {
      final draft = BookingDraft(
        service: sampleService,
        selectedDate: DateTime(2026, 12, 28),
        selectedSlot: BookingTimeSlot(
          startTimeIso: '2026-12-28T05:00:00.000Z',
          endTimeIso: '2026-12-28T05:30:00.000Z',
          startTime: DateTime.utc(2026, 12, 28, 5, 0),
          endTime: DateTime.utc(2026, 12, 28, 5, 30),
          status: SlotAvailabilityStatus.available,
        ),
        stylistName: 'Mr. Pubudu',
        stylistTitle: 'Master Barber',
        customerGender: Gender.male,
      );

      final updated = draft.copyWith(customerGender: Gender.female);
      expect(updated.customerGender, Gender.female);
      expect(draft.toCreateJson(), {
        'service_id': 'svc-1',
        'customer_gender': 'MALE',
        'booking_date': '2026-12-28',
        'start_time': '2026-12-28T05:00:00.000Z',
        'payment_type': 'CASH',
      });
    });

    test('BookingFlowDraft tracks completeness and clearSlot resets selectedSlot only', () {
      const empty = BookingFlowDraft();
      expect(empty.isComplete, isFalse);

      final full = empty.copyWith(
        stylist: sampleStylist,
        service: sampleService,
        selectedDate: DateTime(2026, 1, 9),
        selectedSlot: sampleSlot,
        paymentType: AppointmentPaymentType.wowPoints,
      );
      expect(full.isComplete, isTrue);
      expect(full.toCreatePayload()['booking_date'], '2026-01-09');
      expect(full.toCreatePayload()['payment_type'], 'WOW_POINTS');

      final cleared = full.copyWith(clearSlot: true);
      expect(cleared.selectedSlot, isNull);
      expect(cleared.selectedDate, DateTime(2026, 1, 9));
      expect(cleared.isComplete, isFalse);
    });
  });
}
