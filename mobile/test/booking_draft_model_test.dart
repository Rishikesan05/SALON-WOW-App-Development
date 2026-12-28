import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/data/booking_draft_model.dart';
import 'package:salon_wow/features/booking/data/time_slot_model.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

const _service = SalonService(
  serviceId: 'svc-1',
  stylistId: 'st-1',
  category: ServiceCategory.men,
  name: 'Precision Haircut',
  description: 'Precision scissor cut',
  price: 2500,
  durationMinutes: 45,
  pointsReward: 50,
);

TimeSlot _slot() => TimeSlot.fromJson({
      'start_time': '2026-09-24T09:30:00.000Z',
      'end_time': '2026-09-24T10:15:00.000Z',
      'status': 'AVAILABLE',
    });

void main() {
  group('BookingFlowDraft', () {
    test('empty draft has no stylist, service, date or slot', () {
      const draft = BookingFlowDraft();
      expect(draft.hasStylist, isFalse);
      expect(draft.hasService, isFalse);
      expect(draft.hasDateAndSlot, isFalse);
      expect(draft.isComplete, isFalse);
    });

    test('hasService becomes true when service is set', () {
      const draft = BookingFlowDraft(service: _service);
      expect(draft.hasService, isTrue);
      expect(draft.hasStylist, isFalse);
      expect(draft.hasDateAndSlot, isFalse);
      expect(draft.isComplete, isFalse);
    });

    test('hasDateAndSlot requires both date and slot', () {
      final date = DateTime(2026, 9, 24);
      final slot = _slot();

      expect(
        BookingFlowDraft(selectedDate: date).hasDateAndSlot,
        isFalse,
      );
      expect(
        BookingFlowDraft(selectedSlot: slot).hasDateAndSlot,
        isFalse,
      );
      expect(
        BookingFlowDraft(selectedDate: date, selectedSlot: slot)
            .hasDateAndSlot,
        isTrue,
      );
    });

    test('copyWith updates fields while keeping existing ones', () {
      const draft = BookingFlowDraft(service: _service);
      final updated = draft.copyWith(
        selectedDate: DateTime(2026, 9, 24),
        selectedSlot: _slot(),
        notes: 'Preferred extra volume',
      );

      expect(updated.service, same(_service));
      expect(updated.selectedDate, DateTime(2026, 9, 24));
      expect(updated.selectedSlot, isNotNull);
      expect(updated.notes, 'Preferred extra volume');
    });

    test('copyWith clearSlot removes previously set slot', () {
      final draft = BookingFlowDraft(
        service: _service,
        selectedDate: DateTime(2026, 9, 24),
        selectedSlot: _slot(),
      );

      final cleared = draft.copyWith(clearSlot: true);
      expect(cleared.selectedSlot, isNull);
      expect(cleared.selectedDate, DateTime(2026, 9, 24));
    });

    test('toCreatePayload includes service_id, date, slot and payment', () {
      final draft = BookingFlowDraft(
        service: _service,
        selectedDate: DateTime(2026, 9, 24),
        selectedSlot: _slot(),
      );

      final payload = draft.toCreatePayload();
      expect(payload['service_id'], 'svc-1');
      expect(payload['booking_date'], '2026-09-24');
      expect(payload['start_time'], '2026-09-24T09:30:00.000Z');
      expect(payload['customer_gender'], 'FEMALE');
      expect(payload['payment_type'], isNotEmpty);
    });

    test('toCreatePayload omits service_id when service is null', () {
      final draft = BookingFlowDraft(
        selectedDate: DateTime(2026, 9, 24),
        selectedSlot: _slot(),
      );

      final payload = draft.toCreatePayload();
      expect(payload.containsKey('service_id'), isFalse);
      expect(payload['booking_date'], '2026-09-24');
    });

    test('toCreatePayload uses empty strings for missing date/slot', () {
      const draft = BookingFlowDraft();
      final payload = draft.toCreatePayload();

      expect(payload['booking_date'], '');
      expect(payload['start_time'], '');
      expect(payload['customer_gender'], 'FEMALE');
    });
  });
}