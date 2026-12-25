/// Service category values accepted by the backend (`ServiceCategory` enum in Prisma schema).
enum ServiceCategory {
  men('MEN', 'Men'),
  women('WOMEN', 'Women'),
  kids('KIDS', 'Kids'),
  unisex('UNISEX', 'Unisex');

  final String apiValue;
  final String label;

  const ServiceCategory(this.apiValue, this.label);

  static ServiceCategory fromApiValue(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in ServiceCategory.values) {
      if (value.apiValue == normalized) return value;
    }
    return ServiceCategory.unisex;
  }
}

/// Stylist summary embedded in `/services` and `/services/:id` responses.
class ServiceStylist {
  final String stylistId;
  final String name;
  final String gender;
  final String title;
  final int? experienceYears;

  const ServiceStylist({
    required this.stylistId,
    required this.name,
    required this.gender,
    required this.title,
    this.experienceYears,
  });

  factory ServiceStylist.fromJson(Map<String, dynamic> json) {
    return ServiceStylist(
      stylistId: '${json['stylist_id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      gender: '${json['gender'] ?? ''}',
      title: '${json['title'] ?? ''}',
      experienceYears: _parseOptionalInt(json['experience_years']),
    );
  }
}

/// Salon service returned by `GET /services` and `GET /services/:id`.
class SalonService {
  final String serviceId;
  final String stylistId;
  final ServiceCategory category;
  final String name;
  final String? description;
  final double price;
  final int durationMinutes;
  final int pointsReward;
  final bool isActive;
  final ServiceStylist? stylist;

  const SalonService({
    required this.serviceId,
    required this.stylistId,
    required this.category,
    required this.name,
    this.description,
    required this.price,
    required this.durationMinutes,
    this.pointsReward = 0,
    this.isActive = true,
    this.stylist,
  });

  factory SalonService.fromJson(Map<String, dynamic> json) {
    final rawStylist = json['stylist'];
    final rawDescription = json['description'];

    return SalonService(
      serviceId: '${json['service_id'] ?? ''}',
      stylistId: '${json['stylist_id'] ?? ''}',
      category: ServiceCategory.fromApiValue(json['category'] as String?),
      name: '${json['name'] ?? ''}',
      description: rawDescription is String && rawDescription.trim().isNotEmpty
          ? rawDescription.trim()
          : null,
      price: _parseDouble(json['price']),
      durationMinutes: _parseInt(json['duration_minutes']),
      pointsReward: _parseInt(json['points_reward']),
      isActive: json['is_active'] is bool ? json['is_active'] as bool : true,
      stylist: rawStylist is Map
          ? ServiceStylist.fromJson(Map<String, dynamic>.from(rawStylist))
          : null,
    );
  }
}

/// Optional filter parameters matching backend `ServicesQueryDto`.
class ServiceQuery {
  final ServiceCategory? category;
  final String? stylistId;
  final bool? isActive;
  final String? search;

  const ServiceQuery({
    this.category,
    this.stylistId,
    this.isActive,
    this.search,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (category != null) {
      params['category'] = category!.apiValue;
    }
    final trimmedStylistId = stylistId?.trim();
    if (trimmedStylistId != null && trimmedStylistId.isNotEmpty) {
      params['stylist_id'] = trimmedStylistId;
    }
    if (isActive != null) {
      params['is_active'] = isActive.toString();
    }
    final trimmedSearch = search?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      params['search'] = trimmedSearch;
    }
    return params;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ServiceQuery &&
            other.category == category &&
            other.stylistId == stylistId &&
            other.isActive == isActive &&
            other.search == search);
  }

  @override
  int get hashCode => Object.hash(category, stylistId, isActive, search);
}

enum ServicesFailureType {
  notFound,
  validation,
  network,
  invalidResponse,
  unknown,
}

class ServicesException implements Exception {
  final ServicesFailureType type;
  final String message;

  const ServicesException(this.type, this.message);

  @override
  String toString() => 'ServicesException($type): $message';
}

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? 0.0;
  return 0.0;
}

int _parseInt(dynamic value) {
  return _parseOptionalInt(value) ?? 0;
}

int? _parseOptionalInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}
