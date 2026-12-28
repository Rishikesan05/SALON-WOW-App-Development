class CustomerProfile {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String location;
  final String gender;
  final String tier;
  final String avatarUrl;
  final int wowPoints;
  final int aiCredits;
  final int completedBookings;
  final String lastStylistName;
  final String lastServiceSummary;

  const CustomerProfile({
    this.id = '',
    this.name = '',
    this.phone = '',
    this.email = '',
    this.location = 'Pambahinna, Belihuloya',
    this.gender = 'Male',
    this.tier = 'Silver Member',
    this.avatarUrl = '',
    this.wowPoints = 0,
    this.aiCredits = 2,
    this.completedBookings = 0,
    this.lastStylistName = 'Nirmali F.',
    this.lastServiceSummary = 'Architectural Fade • 14 Mar',
  });

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    num readNum(String key, [num fallback = 0]) {
      final value = data[key];
      if (value is num) return value;
      return num.tryParse(value?.toString() ?? '') ?? fallback;
    }

    String readString(String key, [String fallback = '']) {
      final value = data[key];
      if (value == null) return fallback;
      final str = value.toString().trim();
      return str.isEmpty ? fallback : str;
    }

    final points = readNum('wow_points').toInt();
    final derivedTier = points >= 1000
        ? 'Black Tier'
        : points >= 500
            ? 'Gold Member'
            : 'Silver Member';

    return CustomerProfile(
      id: readString('id', readString('user_id')),
      name: readString('name', readString('full_name')),
      phone: readString('phone', readString('phone_number')),
      email: readString('email'),
      location: readString('location', readString('city', 'Pambahinna, Belihuloya')),
      gender: readString('gender', 'Male'),
      tier: readString('tier', readString('loyalty_tier', derivedTier)),
      avatarUrl: readString('avatar_url', readString('profile_image')),
      wowPoints: points,
      aiCredits: readNum('ai_credits', 2).toInt(),
      completedBookings: readNum('completed_bookings').toInt(),
      lastStylistName: readString('last_stylist_name', 'Nirmali F.'),
      lastServiceSummary:
          readString('last_service_summary', 'Architectural Fade • 14 Mar'),
    );
  }

  CustomerProfile copyWith({
    String? name,
    String? phone,
    String? email,
    String? location,
    String? gender,
    String? tier,
    String? avatarUrl,
    int? wowPoints,
    int? aiCredits,
    int? completedBookings,
    String? lastStylistName,
    String? lastServiceSummary,
  }) {
    return CustomerProfile(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      location: location ?? this.location,
      gender: gender ?? this.gender,
      tier: tier ?? this.tier,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      wowPoints: wowPoints ?? this.wowPoints,
      aiCredits: aiCredits ?? this.aiCredits,
      completedBookings: completedBookings ?? this.completedBookings,
      lastStylistName: lastStylistName ?? this.lastStylistName,
      lastServiceSummary: lastServiceSummary ?? this.lastServiceSummary,
    );
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return 'SW';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class CustomerProfileException implements Exception {
  final String message;
  const CustomerProfileException(this.message);

  @override
  String toString() => message;
}

/// Local user preferences for Settings & Preferences (Screen 30).
class CustomerPreferences {
  final String language;
  final bool syncCalendar;
  final String appearance;
  final bool notificationsEnabled;
  final bool appointmentReminders;
  final bool offersPromotions;
  final bool hairCareRituals;

  const CustomerPreferences({
    this.language = 'English',
    this.syncCalendar = true,
    this.appearance = 'Light (System)',
    this.notificationsEnabled = true,
    this.appointmentReminders = true,
    this.offersPromotions = false,
    this.hairCareRituals = true,
  });

  CustomerPreferences copyWith({
    String? language,
    bool? syncCalendar,
    String? appearance,
    bool? notificationsEnabled,
    bool? appointmentReminders,
    bool? offersPromotions,
    bool? hairCareRituals,
  }) {
    return CustomerPreferences(
      language: language ?? this.language,
      syncCalendar: syncCalendar ?? this.syncCalendar,
      appearance: appearance ?? this.appearance,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      appointmentReminders: appointmentReminders ?? this.appointmentReminders,
      offersPromotions: offersPromotions ?? this.offersPromotions,
      hairCareRituals: hairCareRituals ?? this.hairCareRituals,
    );
  }
}
