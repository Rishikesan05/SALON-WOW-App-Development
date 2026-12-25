import '../../auth/data/auth_models.dart';
import '../../services/data/service_models.dart';

const Duration _colomboOffset = Duration(hours: 5, minutes: 30);

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _shortMonths = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _shortWeekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// Converts a UTC [DateTime] into Sri Lanka wall-clock components (`UTC+05:30`).
DateTime toColomboWallTime(DateTime instant) {
  return instant.toUtc().add(_colomboOffset);
}

/// Formats a [DateTime] as `YYYY-MM-DD` for backend query & DTO fields.
String formatBookingDateYmd(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Formats a calendar month header such as `October 2026`.
String formatMonthYearHeader(DateTime date) {
  return '${_monthNames[date.month - 1]} ${date.year}';
}

/// Formats a compact date label such as `Thu, 24 Oct`.
String formatShortDayMonth(DateTime date) {
  final wd = _shortWeekdays[date.weekday - 1];
  final m = _shortMonths[date.month - 1];
  return '$wd, ${date.day} $m';
}

/// Formats a full appointment date label such as `Thu, 24 Oct 2026`.
String formatFullAppointmentDate(DateTime date) {
  return '${formatShortDayMonth(date)} ${date.year}';
}

/// Formats an ISO/UTC slot timestamp into 12-hour Sri Lanka time (`10:30 AM`).
String formatColomboTime12h(DateTime instant) {
  final wall = toColomboWallTime(instant);
  final hour24 = wall.hour;
  final minute = wall.minute.toString().padLeft(2, '0');
  final period = hour24 >= 12 ? 'PM' : 'AM';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final paddedHour = hour12.toString().padLeft(2, '0');
  return '$paddedHour:$minute $period';
}

/// Infers default booking gender from service category or stylist gender.
Gender inferDefaultBookingGender(SalonService service) {
  if (service.category == ServiceCategory.men) {
    return Gender.male;
  }
  if (service.category == ServiceCategory.women) {
    return Gender.female;
  }
  if (service.stylist?.gender.toUpperCase() == 'MALE') {
    return Gender.male;
  }
  return Gender.female;
}

/// Availability state returned by `/stylists/:id/availability`.
enum SlotAvailabilityStatus {
  available,
  booked,
  blocked;

  static SlotAvailabilityStatus fromApi(String? raw) {
    switch ((raw ?? '').trim().toUpperCase()) {
      case 'BOOKED':
        return SlotAvailabilityStatus.booked;
      case 'BLOCKED':
        return SlotAvailabilityStatus.blocked;
      default:
        return SlotAvailabilityStatus.available;
    }
  }
}

/// Single 30-minute interval slot computed by the backend.
class BookingTimeSlot {
  final String startTimeIso;
  final String endTimeIso;
  final DateTime startTime;
  final DateTime endTime;
  final SlotAvailabilityStatus status;
  final String? blockTitle;

  const BookingTimeSlot({
    required this.startTimeIso,
    required this.endTimeIso,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.blockTitle,
  });

  bool get isAvailable => status == SlotAvailabilityStatus.available;

  bool get isMorning => toColomboWallTime(startTime).hour < 12;

  String get label => formatColomboTime12h(startTime);

  factory BookingTimeSlot.fromJson(Map<String, dynamic> json) {
    final rawStart = '${json['start_time'] ?? ''}';
    final rawEnd = '${json['end_time'] ?? ''}';
    final parsedStart =
        DateTime.tryParse(rawStart)?.toUtc() ?? DateTime.now().toUtc();
    final parsedEnd = DateTime.tryParse(rawEnd)?.toUtc() ??
        parsedStart.add(const Duration(minutes: 30));

    return BookingTimeSlot(
      startTimeIso: rawStart.isNotEmpty ? rawStart : parsedStart.toIso8601String(),
      endTimeIso: rawEnd.isNotEmpty ? rawEnd : parsedEnd.toIso8601String(),
      startTime: parsedStart,
      endTime: parsedEnd,
      status: SlotAvailabilityStatus.fromApi(json['status'] as String?),
      blockTitle: json['block_title'] as String?,
    );
  }
}

/// Stylist availability payload for a given `YYYY-MM-DD`.
class StylistDayAvailability {
  final String stylistId;
  final String stylistName;
  final String stylistGender;
  final String date;
  final int durationMinutes;
  final List<BookingTimeSlot> slots;

  const StylistDayAvailability({
    required this.stylistId,
    required this.stylistName,
    required this.stylistGender,
    required this.date,
    required this.durationMinutes,
    required this.slots,
  });

  List<BookingTimeSlot> get morningSlots =>
      slots.where((s) => s.isMorning).toList();

  List<BookingTimeSlot> get afternoonSlots =>
      slots.where((s) => !s.isMorning).toList();

  factory StylistDayAvailability.fromJson(Map<String, dynamic> json) {
    final rawSlots = json['slots'];
    final parsedSlots = rawSlots is List
        ? rawSlots
            .whereType<Map>()
            .map((item) =>
                BookingTimeSlot.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : const <BookingTimeSlot>[];

    return StylistDayAvailability(
      stylistId: '${json['stylist_id'] ?? ''}',
      stylistName: '${json['stylist_name'] ?? ''}',
      stylistGender: '${json['stylist_gender'] ?? 'FEMALE'}',
      date: '${json['date'] ?? ''}',
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 30,
      slots: parsedSlots,
    );
  }
}

/// Request key for [stylistAvailabilityProvider].
class AvailabilityRequest {
  final String stylistId;
  final Gender fallbackGender;
  final String dateYmd;
  final int durationMinutes;

  const AvailabilityRequest({
    required this.stylistId,
    required this.fallbackGender,
    required this.dateYmd,
    required this.durationMinutes,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AvailabilityRequest &&
            other.stylistId == stylistId &&
            other.fallbackGender == fallbackGender &&
            other.dateYmd == dateYmd &&
            other.durationMinutes == durationMinutes);
  }

  @override
  int get hashCode =>
      Object.hash(stylistId, fallbackGender, dateYmd, durationMinutes);
}

/// Data collected on Screen 22 (Select Date & Time) and reviewed on Screen 23.
class BookingDraft {
  final SalonService service;
  final DateTime selectedDate;
  final BookingTimeSlot selectedSlot;
  final String stylistName;
  final String stylistTitle;
  final Gender customerGender;

  const BookingDraft({
    required this.service,
    required this.selectedDate,
    required this.selectedSlot,
    required this.stylistName,
    required this.stylistTitle,
    required this.customerGender,
  });

  String get bookingDateYmd => formatBookingDateYmd(selectedDate);

  BookingDraft copyWith({
    Gender? customerGender,
  }) {
    return BookingDraft(
      service: service,
      selectedDate: selectedDate,
      selectedSlot: selectedSlot,
      stylistName: stylistName,
      stylistTitle: stylistTitle,
      customerGender: customerGender ?? this.customerGender,
    );
  }

  Map<String, dynamic> toCreateJson() => <String, dynamic>{
        'service_id': service.serviceId,
        'customer_gender': customerGender.apiValue,
        'booking_date': bookingDateYmd,
        'start_time': selectedSlot.startTimeIso,
        'payment_type': 'CASH',
      };
}

/// Lifecycle status of a Salon WOW appointment.
enum AppointmentLifecycleStatus {
  pending('PENDING', 'Pending'),
  confirmed('CONFIRMED', 'Confirmed'),
  completed('COMPLETED', 'Completed'),
  rejected('REJECTED', 'Cancelled');

  final String apiValue;
  final String label;

  const AppointmentLifecycleStatus(this.apiValue, this.label);

  static AppointmentLifecycleStatus fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final s in AppointmentLifecycleStatus.values) {
      if (s.apiValue == normalized) return s;
    }
    return AppointmentLifecycleStatus.pending;
  }
}

/// Created or fetched appointment record (`POST /appointments`, `GET /appointments/my`).
class CustomerAppointment {
  final String appointmentId;
  final DateTime bookingDate;
  final DateTime startTime;
  final DateTime endTime;
  final AppointmentLifecycleStatus status;
  final double totalAmount;
  final String paymentType;
  final int pointsToAward;
  final String serviceName;
  final int durationMinutes;
  final String stylistName;
  final String stylistTitle;

  const CustomerAppointment({
    required this.appointmentId,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.totalAmount,
    required this.paymentType,
    required this.pointsToAward,
    required this.serviceName,
    required this.durationMinutes,
    required this.stylistName,
    required this.stylistTitle,
  });

  String get displayBookingId =>
      appointmentId.startsWith('#') ? appointmentId : '#$appointmentId';

  String get formattedDate => formatFullAppointmentDate(bookingDate);

  String get formattedTime => formatColomboTime12h(startTime);

  bool get isUpcoming =>
      status == AppointmentLifecycleStatus.pending ||
      status == AppointmentLifecycleStatus.confirmed;

  factory CustomerAppointment.fromJson(
    Map<String, dynamic> json, {
    SalonService? fallbackService,
  }) {
    final rawStylist = json['stylist'];
    final stylistMap = rawStylist is Map
        ? Map<String, dynamic>.from(rawStylist)
        : const <String, dynamic>{};

    final rawService = json['service'];
    final serviceMap = rawService is Map
        ? Map<String, dynamic>.from(rawService)
        : const <String, dynamic>{};

    final rawOffer = json['offer'];
    final offerMap = rawOffer is Map
        ? Map<String, dynamic>.from(rawOffer)
        : const <String, dynamic>{};

    final parsedStart =
        DateTime.tryParse('${json['start_time'] ?? ''}')?.toUtc() ??
            DateTime.now().toUtc();
    final parsedEnd = DateTime.tryParse('${json['end_time'] ?? ''}')?.toUtc() ??
        parsedStart.add(
          Duration(minutes: fallbackService?.durationMinutes ?? 45),
        );
    final parsedBookingDate =
        DateTime.tryParse('${json['booking_date'] ?? ''}') ??
            toColomboWallTime(parsedStart);

    final computedDuration = parsedEnd.difference(parsedStart).inMinutes;
    final resolvedDuration = computedDuration > 0
        ? computedDuration
        : (fallbackService?.durationMinutes ?? 45);

    final rawAmount = json['total_amount'];
    final parsedAmount = rawAmount is num
        ? rawAmount.toDouble()
        : (double.tryParse('${rawAmount ?? ''}') ??
            fallbackService?.price ??
            0);

    final resolvedTitle = '${serviceMap['name'] ?? offerMap['title'] ?? ''}'
        .trim();

    return CustomerAppointment(
      appointmentId: '${json['appointment_id'] ?? 'WOW-00001'}',
      bookingDate: DateTime(
        parsedBookingDate.year,
        parsedBookingDate.month,
        parsedBookingDate.day,
      ),
      startTime: parsedStart,
      endTime: parsedEnd,
      status: AppointmentLifecycleStatus.fromApi(json['status'] as String?),
      totalAmount: parsedAmount,
      paymentType: '${json['payment_type'] ?? 'CASH'}',
      pointsToAward: (json['points_to_award'] as num?)?.toInt() ??
          (fallbackService?.pointsReward ?? 0),
      serviceName: resolvedTitle.isNotEmpty
          ? resolvedTitle
          : (fallbackService?.name ?? 'Salon Service'),
      durationMinutes: resolvedDuration,
      stylistName: '${stylistMap['name'] ?? ''}'.trim().isNotEmpty
          ? '${stylistMap['name']}'
          : (fallbackService?.stylist?.name ?? 'Salon WOW Stylist'),
      stylistTitle: '${stylistMap['title'] ?? ''}'.trim().isNotEmpty
          ? '${stylistMap['title']}'
          : (fallbackService?.stylist?.title ?? 'Senior Stylist'),
    );
  }
}

enum BookingFailureType {
  unauthorized,
  conflict,
  notFound,
  validation,
  network,
  unknown,
}

class BookingException implements Exception {
  final BookingFailureType type;
  final String message;

  const BookingException(this.type, this.message);

  @override
  String toString() => 'BookingException($type): $message';
}
