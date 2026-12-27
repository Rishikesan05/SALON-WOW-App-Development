/// Models for Admin Profile, Salon Settings, and Salon Policies.
/// Mirrors NestJS `SalonSettings` and `User` profile DTOs.
class SalonSettingsModel {
  final String salonId;
  final String name;
  final String phone;
  final String address;
  final String city;
  final double? latitude;
  final double? longitude;
  final int establishedYear;
  final String currency;
  final String opensAt;
  final String closesAt;
  final double googleRating;
  final int googleReviewCount;

  const SalonSettingsModel({
    required this.salonId,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    this.latitude,
    this.longitude,
    this.establishedYear = 2019,
    this.currency = 'LKR',
    required this.opensAt,
    required this.closesAt,
    this.googleRating = 4.9,
    this.googleReviewCount = 184,
  });

  factory SalonSettingsModel.fromJson(Map<String, dynamic> json) {
    return SalonSettingsModel(
      salonId: (json['salon_id'] ?? json['salonId'] ?? '').toString(),
      name: (json['name'] ?? 'Salon WOW').toString(),
      phone: (json['phone'] ?? '+94771234567').toString(),
      address: (json['address'] ?? 'Pambahinna, Ratnapura').toString(),
      city: (json['city'] ?? 'Belihuloya').toString(),
      latitude: _parseDoubleOrNull(json['latitude']),
      longitude: _parseDoubleOrNull(json['longitude']),
      establishedYear: _parseInt(json['established_year'], 2019),
      currency: (json['currency'] ?? 'LKR').toString(),
      opensAt: _normalizeTime((json['opens_at'] ?? '09:00').toString()),
      closesAt: _normalizeTime((json['closes_at'] ?? '19:00').toString()),
      googleRating: _parseDoubleOrNull(json['google_rating']) ?? 4.9,
      googleReviewCount: _parseInt(json['google_review_count'], 184),
    );
  }

  Map<String, dynamic> toUpdateJson() => {
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'city': city.trim(),
        'opens_at': opensAt.trim(),
        'closes_at': closesAt.trim(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };

  SalonSettingsModel copyWith({
    String? name,
    String? phone,
    String? address,
    String? city,
    double? latitude,
    double? longitude,
    String? opensAt,
    String? closesAt,
  }) {
    return SalonSettingsModel(
      salonId: salonId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      establishedYear: establishedYear,
      currency: currency,
      opensAt: opensAt ?? this.opensAt,
      closesAt: closesAt ?? this.closesAt,
      googleRating: googleRating,
      googleReviewCount: googleReviewCount,
    );
  }

  static double? _parseDoubleOrNull(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  static int _parseInt(dynamic v, int fallback) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? fallback;
  }

  static String _normalizeTime(String raw) {
    final trimmed = raw.trim();
    final tIndex = trimmed.indexOf('T');
    final timePart = tIndex != -1 ? trimmed.substring(tIndex + 1) : trimmed;
    final parts = timePart.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return trimmed;
  }
}

class SalonPolicyItem {
  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;

  const SalonPolicyItem({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  SalonPolicyItem copyWith({
    String? title,
    String? body,
    DateTime? updatedAt,
  }) {
    return SalonPolicyItem(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AdminProfileException implements Exception {
  final String message;
  const AdminProfileException(this.message);

  @override
  String toString() => message;
}
