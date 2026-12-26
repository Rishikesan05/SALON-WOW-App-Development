/// Gender values accepted by backend (`Gender` enum in Prisma schema).
enum StylistGender {
  male('MALE', 'Male'),
  female('FEMALE', 'Female');

  final String apiValue;
  final String label;

  const StylistGender(this.apiValue, this.label);

  static StylistGender fromApiValue(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in StylistGender.values) {
      if (value.apiValue == normalized) return value;
    }
    return StylistGender.female;
  }
}

/// Status values accepted by backend (`StylistStatus` enum in Prisma schema).
enum StylistStatus {
  active('ACTIVE', 'Active'),
  inactive('INACTIVE', 'On Leave');

  final String apiValue;
  final String label;

  const StylistStatus(this.apiValue, this.label);

  static StylistStatus fromApiValue(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in StylistStatus.values) {
      if (value.apiValue == normalized) return value;
    }
    return StylistStatus.active;
  }
}

/// Stylist returned by `/stylists` endpoints.
class StylistProfile {
  final String stylistId;
  final String name;
  final StylistGender gender;
  final String title;
  final String specialization;
  final int experienceYears;
  final StylistStatus status;

  const StylistProfile({
    required this.stylistId,
    required this.name,
    required this.gender,
    required this.title,
    required this.specialization,
    required this.experienceYears,
    required this.status,
  });

  factory StylistProfile.fromJson(Map<String, dynamic> json) {
    return StylistProfile(
      stylistId: '${json['stylist_id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      gender: StylistGender.fromApiValue(json['gender'] as String?),
      title: '${json['title'] ?? ''}',
      specialization: '${json['specialization'] ?? ''}',
      experienceYears: _parseInt(json['experience_years']),
      status: StylistStatus.fromApiValue(json['status'] as String?),
    );
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }
}

/// Optional filter parameters matching backend `StylistsQueryDto`.
class StylistsQuery {
  final StylistGender? gender;
  final StylistStatus? status;

  const StylistsQuery({this.gender, this.status});

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (gender != null) params['gender'] = gender!.apiValue;
    if (status != null) params['status'] = status!.apiValue;
    return params;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is StylistsQuery &&
            other.gender == gender &&
            other.status == status);
  }

  @override
  int get hashCode => Object.hash(gender, status);
}

enum StylistsFailureType {
  notFound,
  validation,
  network,
  invalidResponse,
  unknown,
}

class StylistsException implements Exception {
  final StylistsFailureType type;
  final String message;

  const StylistsException(this.type, this.message);

  @override
  String toString() => 'StylistsException($type): $message';
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}
