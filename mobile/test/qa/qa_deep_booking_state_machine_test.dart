import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/application/booking_draft_notifier.dart';
import 'package:salon_wow/features/booking/data/appointment_model.dart';
import 'package:salon_wow/features/booking/data/stylist_model.dart';
import 'package:salon_wow/features/booking/data/time_slot_model.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

void main() {
  const maleStylist = Stylist(
    stylistId: 'st-male',
    name: 'Mr. Pubudu',
    gender: 'MALE',
    title: 'Master Barber',
    specialization: 'Architectural Fades',
    experienceYears: 9,
  );

  const femaleStylist = Stylist(
    stylistId: 'st-female',
    name: 'Mrs. Pubudu',
    gender: 'FEMALE',
    title: 'Creative Director',
    specialization: 'Colour & Bridal',
    experienceYears: 11,
  );

  const menService = SalonService(
    serviceId: 'svc-men',
    stylistId: 'st-male',
    category: ServiceCategory.men,
    name: 'Executive Fade',
    price: 2200,
    durationMinutes: 45,
    pointsReward: 22,
  );

  const womenService = SalonService(
    serviceId: 'svc-women',
    stylistId: 'st-female',
    category: ServiceCategory.women,
    name: 'Keratin Gloss',
    price: 8500,
    durationMinutes: 90,
    pointsReward: 85,
  );

  final morningSlot = TimeSlot(
    startTimeIso: '2026-12-29T04:00:00.000Z',
    endTimeIso: '2026-12-29T04:45:00.000Z',
    startTime: DateTime.utc(2026, 12, 29, 4, 0),
    endTime: DateTime.utc(2026, 12, 29, 4, 45),
    status: TimeSlotStatus.available,
  );

  final afternoonSlot = TimeSlot(
    startTimeIso: '2026-12-29T09:00:00.000Z',
    endTimeIso: '2026-12-29T09:45:00.000Z',
    startTime: DateTime.utc(2026, 12, 29, 9, 0),
    endTime: DateTime.utc(2026, 12, 29, 9, 45),
    status: TimeSlotStatus.available,
  );

  ProviderContainer makeContainer() {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    return c;
  }

  group('QA Deep — BookingDraftNotifier state machine', () {
    test('initial state is completely empty with cash default', () {
      final container = makeContainer();
      final state = container.read(bookingDraftProvider);

      expect(state.hasStylist, isFalse);
      expect(state.hasService, isFalse);
      expect(state.hasDateAndSlot, isFalse);
      expect(state.isComplete, isFalse);
      expect(state.paymentType, AppointmentPaymentType.cash);
      expect(state.notes, isNull);
    });

    test('walks full happy-path step sequence to completion', () {
      final container = makeContainer();
      final notifier = container.read(bookingDraftProvider.notifier);

      notifier.selectStylist(maleStylist);
      expect(container.read(bookingDraftProvider).hasStylist, isTrue);
      expect(container.read(bookingDraftProvider).isComplete, isFalse);

      notifier.selectService(menService);
      expect(container.read(bookingDraftProvider).hasService, isTrue);
      expect(container.read(bookingDraftProvider).isComplete, isFalse);

      notifier.selectDate(DateTime(2026, 12, 29));
      expect(container.read(bookingDraftProvider).hasDateAndSlot, isFalse);
      expect(container.read(bookingDraftProvider).isComplete, isFalse);

      notifier.selectTimeSlot(morningSlot);
      final ready = container.read(bookingDraftProvider);
      expect(ready.hasDateAndSlot, isTrue);
      expect(ready.isComplete, isTrue);

      final payload = ready.toCreatePayload();
      expect(payload['service_id'], 'svc-men');
      expect(payload['customer_gender'], 'MALE');
      expect(payload['booking_date'], '2026-12-29');
      expect(payload['start_time'], morningSlot.startTimeIso);
      expect(payload['payment_type'], 'CASH');
    });

    test('changing stylist clears previously selected slot but retains date and service', () {
      final container = makeContainer();
      final notifier = container.read(bookingDraftProvider.notifier);

      notifier.selectStylist(maleStylist);
      notifier.selectService(menService);
      notifier.selectDate(DateTime(2026, 12, 29));
      notifier.selectTimeSlot(morningSlot);
      expect(container.read(bookingDraftProvider).isComplete, isTrue);

      notifier.selectStylist(femaleStylist);
      final state = container.read(bookingDraftProvider);
      expect(state.stylist?.stylistId, 'st-female');
      expect(state.service?.serviceId, 'svc-men');
      expect(state.selectedDate, DateTime(2026, 12, 29));
      expect(state.selectedSlot, isNull);
      expect(state.isComplete, isFalse);
      expect(state.toCreatePayload()['customer_gender'], 'FEMALE');
    });

    test('changing service clears previously selected slot but preserves stylist and date', () {
      final container = makeContainer();
      final notifier = container.read(bookingDraftProvider.notifier);

      notifier.selectStylist(femaleStylist);
      notifier.selectService(menService);
      notifier.selectDate(DateTime(2026, 12, 29));
      notifier.selectTimeSlot(morningSlot);

      notifier.selectService(womenService);
      final state = container.read(bookingDraftProvider);
      expect(state.service?.serviceId, 'svc-women');
      expect(state.stylist?.stylistId, 'st-female');
      expect(state.selectedDate, DateTime(2026, 12, 29));
      expect(state.selectedSlot, isNull);
      expect(state.isComplete, isFalse);
    });

    test('changing date clears previously selected slot and updates payload booking_date', () {
      final container = makeContainer();
      final notifier = container.read(bookingDraftProvider.notifier);

      notifier.selectStylist(maleStylist);
      notifier.selectService(menService);
      notifier.selectDate(DateTime(2026, 12, 29));
      notifier.selectTimeSlot(morningSlot);

      notifier.selectDate(DateTime(2027, 1, 3));
      final state = container.read(bookingDraftProvider);
      expect(state.selectedSlot, isNull);
      expect(state.isComplete, isFalse);
      expect(state.toCreatePayload()['booking_date'], '2027-01-03');
    });

    test('payment type and notes changes do not invalidate the selected slot', () {
      final container = makeContainer();
      final notifier = container.read(bookingDraftProvider.notifier);

      notifier.selectStylist(maleStylist);
      notifier.selectService(menService);
      notifier.selectDate(DateTime(2026, 12, 29));
      notifier.selectTimeSlot(afternoonSlot);

      notifier.selectPaymentType(AppointmentPaymentType.wowPoints);
      notifier.setNotes('Low taper around the ears');

      final state = container.read(bookingDraftProvider);
      expect(state.isComplete, isTrue);
      expect(state.selectedSlot, same(afternoonSlot));
      expect(state.paymentType, AppointmentPaymentType.wowPoints);
      expect(state.notes, 'Low taper around the ears');
      expect(state.toCreatePayload()['payment_type'], 'WOW_POINTS');
    });

    test('reset restores the draft back to its initial empty state', () {
      final container = makeContainer();
      final notifier = container.read(bookingDraftProvider.notifier);

      notifier.selectStylist(femaleStylist);
      notifier.selectService(womenService);
      notifier.selectDate(DateTime(2026, 12, 30));
      notifier.selectTimeSlot(morningSlot);
      notifier.selectPaymentType(AppointmentPaymentType.wowPoints);
      notifier.setNotes('VIP room');

      notifier.reset();
      final state = container.read(bookingDraftProvider);
      expect(state.stylist, isNull);
      expect(state.service, isNull);
      expect(state.selectedDate, isNull);
      expect(state.selectedSlot, isNull);
      expect(state.paymentType, AppointmentPaymentType.cash);
      expect(state.notes, isNull);
      expect(state.isComplete, isFalse);
    });

    test('toCreatePayload handles incomplete draft safely with empty strings and default gender', () {
      final container = makeContainer();
      final payload = container.read(bookingDraftProvider).toCreatePayload();

      expect(payload.containsKey('service_id'), isFalse);
      expect(payload['customer_gender'], 'FEMALE');
      expect(payload['booking_date'], '');
      expect(payload['start_time'], '');
      expect(payload['payment_type'], 'CASH');
    });

    test('multiple rapid slot switches keep only the final selected slot', () {
      final container = makeContainer();
      final notifier = container.read(bookingDraftProvider.notifier);

      notifier.selectStylist(maleStylist);
      notifier.selectService(menService);
      notifier.selectDate(DateTime(2026, 12, 29));
      notifier.selectTimeSlot(morningSlot);
      notifier.selectTimeSlot(afternoonSlot);
      notifier.selectTimeSlot(morningSlot);

      final state = container.read(bookingDraftProvider);
      expect(state.selectedSlot?.startTimeIso, morningSlot.startTimeIso);
      expect(state.isComplete, isTrue);
    });

    test('notifies Riverpod listeners on every state transition', () {
      final container = makeContainer();
      var events = 0;
      container.listen(bookingDraftProvider, (_, __) => events++);

      final notifier = container.read(bookingDraftProvider.notifier);
      notifier.selectStylist(maleStylist);
      notifier.selectService(menService);
      notifier.selectDate(DateTime(2026, 12, 29));
      notifier.selectTimeSlot(morningSlot);
      notifier.selectPaymentType(AppointmentPaymentType.wowPoints);
      notifier.setNotes('Extra styling');
      notifier.reset();

      expect(events, 7);
    });
  });
}
