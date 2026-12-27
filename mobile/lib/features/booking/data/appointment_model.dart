/// Appointment lifecycle enum matching backend `AppointmentStatus`.
enum AppointmentStatus {
  pending('PENDING', 'Pending'),
  confirmed('CONFIRMED', 'Confirmed'),
  completed('COMPLETED', 'Completed'),
  rejected('REJECTED', 'Cancelled');

  final String apiValue;
  final String label;

  const AppointmentStatus(this.apiValue, this.label);

  static AppointmentStatus fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in AppointmentStatus.values) {
      if (value.apiValue == normalized) return value;
    }
    return AppointmentStatus.pending;
  }
}

/// Payment type accepted when creating an appointment.
enum AppointmentPaymentType {
  cash('CASH', 'Pay at Salon'),
  wowPoints('WOW_POINTS', 'WOW Points');

  final String apiValue;
  final String label;

  const AppointmentPaymentType(this.apiValue, this.label);

  static AppointmentPaymentType fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in AppointmentPaymentType.values) {
      if (value.apiValue == normalized) return value;
    }
    return AppointmentPaymentType.cash;
  }
}

/// Core Appointment model representing rows from `/appointments`.
class Appointment {
  final String appointmentId;
  final String customerId;
  final String customerGender;
  final String stylistId;
  final String? serviceId;
  final String? offerId;
  final DateTime bookingDate;
  final DateTime startTime;
  final DateTime endTime;
  final AppointmentStatus status;
  final double totalAmount;
  final AppointmentPaymentType paymentType;
  final int pointsToAward;

  const Appointment({
    required this.appointmentId,
    required this.customerId,
    required this.customerGender,
    required this.stylistId,
    this.serviceId,
    this.offerId,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.totalAmount,
    this.paymentType = AppointmentPaymentType.cash,
    this.pointsToAward = 0,
  });

  bool get isUpcoming =>
      status == AppointmentStatus.pending ||
      status == AppointmentStatus.confirmed;

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final parsedStart =
        DateTime.tryParse('${json['start_time'] ?? ''}')?.toUtc() ??
            DateTime.now().toUtc();
    final parsedEnd = DateTime.tryParse('${json['end_time'] ?? ''}')?.toUtc() ??
        parsedStart.add(const Duration(minutes: 30));
    final parsedDate =
        DateTime.tryParse('${json['booking_date'] ?? ''}') ?? parsedStart;

    final rawAmount = json['total_amount'];
    final amount = rawAmount is num
        ? rawAmount.toDouble()
        : (double.tryParse('${rawAmount ?? ''}') ?? 0.0);

    return Appointment(
      appointmentId: '${json['appointment_id'] ?? ''}',
      customerId: '${json['customer_id'] ?? ''}',
      customerGender: '${json['customer_gender'] ?? 'FEMALE'}'.toUpperCase(),
      stylistId: '${json['stylist_id'] ?? ''}',
      serviceId: json['service_id'] as String?,
      offerId: json['offer_id'] as String?,
      bookingDate: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      startTime: parsedStart,
      endTime: parsedEnd,
      status: AppointmentStatus.fromApi(json['status'] as String?),
      totalAmount: amount,
      paymentType:
          AppointmentPaymentType.fromApi(json['payment_type'] as String?),
      pointsToAward: (json['points_to_award'] as num?)?.toInt() ?? 0,
    );
  }
}
