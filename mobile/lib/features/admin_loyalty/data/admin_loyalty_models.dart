/// Models for Admin Customer Directory & WOW Points Loyalty management.
/// Mirrors NestJS `UsersController` (`/users` & `/users/:id/loyalty`) DTOs.
enum AdminLoyaltyTier {
  silver,
  gold,
  platinum;

  String get apiValue => name.toUpperCase();

  String get label {
    switch (this) {
      case AdminLoyaltyTier.silver:
        return 'Silver';
      case AdminLoyaltyTier.gold:
        return 'Gold';
      case AdminLoyaltyTier.platinum:
        return 'Platinum';
    }
  }

  static AdminLoyaltyTier fromApi(String? raw) {
    switch ((raw ?? '').trim().toUpperCase()) {
      case 'GOLD':
        return AdminLoyaltyTier.gold;
      case 'PLATINUM':
        return AdminLoyaltyTier.platinum;
      default:
        return AdminLoyaltyTier.silver;
    }
  }
}

class AdminCustomerSummary {
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String gender;
  final String cityLocation;
  final int loyaltyPoints;
  final AdminLoyaltyTier loyaltyTier;
  final int aiCredits;

  const AdminCustomerSummary({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.gender,
    required this.cityLocation,
    required this.loyaltyPoints,
    required this.loyaltyTier,
    this.aiCredits = 2,
  });

  factory AdminCustomerSummary.fromJson(Map<String, dynamic> json) {
    return AdminCustomerSummary(
      userId: (json['user_id'] ?? json['id'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['fullName'] ?? 'Customer').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      gender: (json['gender'] ?? 'MALE').toString(),
      cityLocation: (json['city_location'] ?? 'Belihuloya').toString(),
      loyaltyPoints: _toInt(json['loyalty_points'] ?? json['loyaltyPoints']),
      loyaltyTier: AdminLoyaltyTier.fromApi(
        (json['loyalty_tier'] ?? json['loyaltyTier'])?.toString(),
      ),
      aiCredits: _toInt(json['ai_credits'] ?? json['aiCredits'], fallback: 2),
    );
  }

  AdminCustomerSummary copyWith({
    int? loyaltyPoints,
    AdminLoyaltyTier? loyaltyTier,
  }) {
    return AdminCustomerSummary(
      userId: userId,
      fullName: fullName,
      email: email,
      phone: phone,
      gender: gender,
      cityLocation: cityLocation,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      loyaltyTier: loyaltyTier ?? this.loyaltyTier,
      aiCredits: aiCredits,
    );
  }

  static int _toInt(dynamic raw, {int fallback = 0}) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '') ?? fallback;
  }
}

class AdminLoyaltyQuery {
  final String search;
  final AdminLoyaltyTier? tier;

  const AdminLoyaltyQuery({
    this.search = '',
    this.tier,
  });

  Map<String, dynamic> toQueryParams() => {
        if (search.trim().isNotEmpty) 'search': search.trim(),
        if (tier != null) 'loyalty_tier': tier!.apiValue,
      };

  AdminLoyaltyQuery copyWith({
    String? search,
    AdminLoyaltyTier? tier,
    bool clearTier = false,
  }) {
    return AdminLoyaltyQuery(
      search: search ?? this.search,
      tier: clearTier ? null : (tier ?? this.tier),
    );
  }
}

class AdminLoyaltyException implements Exception {
  final String message;
  const AdminLoyaltyException(this.message);

  @override
  String toString() => message;
}
