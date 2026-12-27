import '../../services/data/service_models.dart';
import 'appointment_model.dart';
import 'stylist_model.dart';
import 'time_slot_model.dart';

/// Multi-step booking draft holding selections across the customer booking flow.
class BookingFlowDraft {
  final Stylist? stylist;
  final SalonService? service;
  final DateTime? selectedDate;
  final TimeSlot? selectedSlot;
  final AppointmentPaymentType paymentType;
  final String? notes;

  const BookingFlowDraft({
    this.stylist,
    this.service,
    this.selectedDate,
    this.selectedSlot,
    this.paymentType = AppointmentPaymentType.cash,
    this.notes,
  });

  bool get hasStylist => stylist != null;

  bool get hasService => service != null;

  bool get hasDateAndSlot => selectedDate != null && selectedSlot != null;

  bool get isComplete => hasStylist && hasService && hasDateAndSlot;

  BookingFlowDraft copyWith({
    Stylist? stylist,
    SalonService? service,
    DateTime? selectedDate,
    TimeSlot? selectedSlot,
    AppointmentPaymentType? paymentType,
    String? notes,
    bool clearSlot = false,
  }) {
    return BookingFlowDraft(
      stylist: stylist ?? this.stylist,
      service: service ?? this.service,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedSlot: clearSlot ? null : (selectedSlot ?? this.selectedSlot),
      paymentType: paymentType ?? this.paymentType,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toCreatePayload() {
    final date = selectedDate;
    final dateYmd = date == null
        ? ''
        : '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}';

    return <String, dynamic>{
      if (service != null) 'service_id': service!.serviceId,
      'customer_gender': stylist?.gender ?? 'FEMALE',
      'booking_date': dateYmd,
      'start_time': selectedSlot?.startTimeIso ?? '',
      'payment_type': paymentType.apiValue,
    };
  }
}
