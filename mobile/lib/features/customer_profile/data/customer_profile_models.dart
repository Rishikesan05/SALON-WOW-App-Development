class CustomerProfile {
  final String id;
  final String name;
  final String phone;
  final String email;
  final int wowPoints;
  final int completedBookings;

  const CustomerProfile({
    this.id = '',
    this.name = '',
    this.phone = '',
    this.email = '',
    this.wowPoints = 0,
    this.completedBookings = 0,
  });

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    num readNum(String key) {
      final value = data[key];
      return value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
    }

    return CustomerProfile(
      id: (data['id'] ?? data['user_id'] ?? '').toString(),
      name: (data['name'] ?? data['full_name'] ?? '').toString(),
      phone: (data['phone'] ?? data['phone_number'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      wowPoints: readNum('wow_points').toInt(),
      completedBookings: readNum('completed_bookings').toInt(),
    );
  }

  CustomerProfile copyWith({
    String? name,
    String? phone,
    String? email,
  }) {
    return CustomerProfile(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      wowPoints: wowPoints,
      completedBookings: completedBookings,
    );
  }
}

class CustomerProfileException implements Exception {
  final String message;
  const CustomerProfileException(this.message);

  @override
  String toString() => message;
}
