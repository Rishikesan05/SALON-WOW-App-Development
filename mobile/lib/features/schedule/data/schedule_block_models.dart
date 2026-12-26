/// UI restriction types from the Figma Block Schedule screen.
/// Backend does not have a dedicated `type` column, so we persist the selected
/// type as a `[Type]` tag at the start of `reason`, and fall back to keyword
/// detection for older/seed rows.
enum ScheduleBlockType {
  holiday('Holiday'),
  maintenance('Maintenance'),
  training('Training'),
  personal('Personal');

  final String label;

  const ScheduleBlockType(this.label);

  static ScheduleBlockType fromBlock({
    required String title,
    String? reason,
  }) {
    final rawReason = (reason ?? '').trim();
    final tagMatch = RegExp(r'^\[([^\]]+)\]').firstMatch(rawReason);
    if (tagMatch != null) {
      final tag = tagMatch.group(1)!.trim().toLowerCase();
      for (final value in ScheduleBlockType.values) {
        if (value.label.toLowerCase() == tag) return value;
      }
    }

<<<<<<< HEAD
    final combined = '$rawReason $title'.toLowerCase();
=======
    final combined = '${rawReason} $title'.toLowerCase();
>>>>>>> b11cd3f3cbfdd383af5ed0231ce8e270a1b9dbb5
    if (combined.contains('holiday') ||
        combined.contains('closure') ||
        combined.contains('christmas')) {
      return ScheduleBlockType.holiday;
    }
    if (combined.contains('maintenance') ||
        combined.contains('rewiring') ||
        combined.contains('repair') ||
        combined.contains('upgrade')) {
      return ScheduleBlockType.maintenance;
    }
    if (combined.contains('training') ||
        combined.contains('masterclass') ||
        combined.contains('workshop')) {
      return ScheduleBlockType.training;
    }
    return ScheduleBlockType.personal;
  }
}

/// Schedule block returned by `GET /salon/schedule-blocks`.
class ScheduleBlock {
  final String blockId;
  final String salonId;
  final String? stylistId;
  final String title;
  final String? reason;
  final DateTime startTime;
  final DateTime endTime;
  final bool isFullDay;
  final String? stylistName;
  final String? stylistGender;

  const ScheduleBlock({
    required this.blockId,
    required this.salonId,
    this.stylistId,
    required this.title,
    this.reason,
    required this.startTime,
    required this.endTime,
    this.isFullDay = false,
    this.stylistName,
    this.stylistGender,
  });

  factory ScheduleBlock.fromJson(Map<String, dynamic> json) {
    final rawStylist = json['stylist'];

    DateTime parseDate(dynamic value) {
      if (value is String) {
        return DateTime.tryParse(value)?.toLocal() ?? DateTime.now();
      }
      return DateTime.now();
    }

    return ScheduleBlock(
      blockId: '${json['block_id'] ?? ''}',
      salonId: '${json['salon_id'] ?? ''}',
      stylistId:
          json['stylist_id'] is String ? json['stylist_id'] as String : null,
      title: '${json['title'] ?? ''}',
      reason: json['reason'] is String ? json['reason'] as String : null,
      startTime: parseDate(json['start_time']),
      endTime: parseDate(json['end_time']),
      isFullDay: json['is_full_day'] is bool
          ? json['is_full_day'] as bool
          : false,
      stylistName:
          rawStylist is Map ? rawStylist['name']?.toString() : null,
      stylistGender:
          rawStylist is Map ? rawStylist['gender']?.toString() : null,
    );
  }

  ScheduleBlockType get type =>
      ScheduleBlockType.fromBlock(title: title, reason: reason);

  /// Reason with the persisted `[Type]` prefix removed for display.
  String get note {
    final raw = (reason ?? '').trim();
    return raw.replaceFirst(RegExp(r'^\[[^\]]+\]\s*'), '').trim();
  }

  bool get isActive => endTime.isAfter(DateTime.now());

  bool get isPast => !isActive;
}

enum ScheduleFailureType {
  notFound,
  validation,
  network,
  invalidResponse,
  unknown,
}

class ScheduleException implements Exception {
  final ScheduleFailureType type;
  final String message;

  const ScheduleException(this.type, this.message);

  @override
  String toString() => 'ScheduleException($type): $message';
}