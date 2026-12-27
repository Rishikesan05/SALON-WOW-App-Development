/// Availability status values returned by `/stylists/:id/availability`.
enum TimeSlotStatus {
  available('AVAILABLE', 'Available'),
  booked('BOOKED', 'Booked'),
  blocked('BLOCKED', 'Blocked');

  final String apiValue;
  final String label;

  const TimeSlotStatus(this.apiValue, this.label);

  static TimeSlotStatus fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in TimeSlotStatus.values) {
      if (value.apiValue == normalized) return value;
    }
    return TimeSlotStatus.available;
  }
}

/// Time slot model with UTC start/end timestamps and availability status.
class TimeSlot {
  final String startTimeIso;
  final String endTimeIso;
  final DateTime startTime;
  final DateTime endTime;
  final TimeSlotStatus status;
  final String? blockTitle;

  const TimeSlot({
    required this.startTimeIso,
    required this.endTimeIso,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.blockTitle,
  });

  bool get isAvailable => status == TimeSlotStatus.available;

  bool get isBooked => status == TimeSlotStatus.booked;

  bool get isBlocked => status == TimeSlotStatus.blocked;

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    final rawStart = '${json['start_time'] ?? ''}';
    final rawEnd = '${json['end_time'] ?? ''}';
    final parsedStart =
        DateTime.tryParse(rawStart)?.toUtc() ?? DateTime.now().toUtc();
    final parsedEnd = DateTime.tryParse(rawEnd)?.toUtc() ??
        parsedStart.add(const Duration(minutes: 30));

    return TimeSlot(
      startTimeIso:
          rawStart.isNotEmpty ? rawStart : parsedStart.toIso8601String(),
      endTimeIso: rawEnd.isNotEmpty ? rawEnd : parsedEnd.toIso8601String(),
      startTime: parsedStart,
      endTime: parsedEnd,
      status: TimeSlotStatus.fromApi(json['status'] as String?),
      blockTitle: json['block_title'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'start_time': startTimeIso,
        'end_time': endTimeIso,
        'status': status.apiValue,
        if (blockTitle != null) 'block_title': blockTitle,
      };
}
