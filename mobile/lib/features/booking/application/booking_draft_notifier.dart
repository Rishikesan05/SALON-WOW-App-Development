import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/data/service_models.dart';
import '../data/appointment_model.dart';
import '../data/booking_draft_model.dart';
import '../data/stylist_model.dart';
import '../data/time_slot_model.dart';

/// State notifier coordinating selections across the multi-step booking flow.
class BookingDraftNotifier extends Notifier<BookingFlowDraft> {
  @override
  BookingFlowDraft build() => const BookingFlowDraft();

  void selectStylist(Stylist stylist) {
    state = state.copyWith(stylist: stylist, clearSlot: true);
  }

  void selectService(SalonService service) {
    state = state.copyWith(service: service, clearSlot: true);
  }

  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date, clearSlot: true);
  }

  void selectTimeSlot(TimeSlot slot) {
    state = state.copyWith(selectedSlot: slot);
  }

  void selectPaymentType(AppointmentPaymentType paymentType) {
    state = state.copyWith(paymentType: paymentType);
  }

  void setNotes(String? notes) {
    state = state.copyWith(notes: notes);
  }

  void reset() {
    state = const BookingFlowDraft();
  }
}

final bookingDraftProvider =
    NotifierProvider<BookingDraftNotifier, BookingFlowDraft>(
  BookingDraftNotifier.new,
);
