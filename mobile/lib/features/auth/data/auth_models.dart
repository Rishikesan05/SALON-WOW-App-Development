/// Gender values accepted by the backend (`Gender` enum in Prisma schema).
enum Gender {
  female('FEMALE', 'Female'),
  male('MALE', 'Male');

  final String apiValue;
  final String label;

  const Gender(this.apiValue, this.label);
}

/// Authenticated user returned by `/auth/login`, `/auth/register`.
class AuthUser {
  final String userId;
  final String fullName;
  final String phone;
  final String email;
  final String role;
  final int aiCredits;
  final int loyaltyPoints;
  final String loyaltyTier;

  const AuthUser({
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.role,
    this.aiCredits = 0,
    this.loyaltyPoints = 0,
    this.loyaltyTier = 'SILVER',
  });

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'there' : parts.first;
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      userId: '${json['user_id'] ?? ''}',
      fullName: '${json['full_name'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      email: '${json['email'] ?? ''}',
      role: '${json['role'] ?? 'CUSTOMER'}',
      aiCredits: (json['ai_credits'] as num?)?.toInt() ?? 0,
      loyaltyPoints: (json['loyalty_points'] as num?)?.toInt() ?? 0,
      loyaltyTier: '${json['loyalty_tier'] ?? 'SILVER'}',
    );
  }
}

/// Access/refresh tokens plus the signed-in user.
class AuthSession {
  final String accessToken;
  final String refreshToken;
  final AuthUser user;

  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: '${json['access_token'] ?? ''}',
      refreshToken: '${json['refresh_token'] ?? ''}',
      user: AuthUser.fromJson(
        Map<String, dynamic>.from(json['user'] as Map? ?? const {}),
      ),
    );
  }
}

/// Values collected on the Create account screen, held until the phone
/// number has been verified and the account is actually created.
class RegisterDraft {
  final String fullName;
  final String phone; // +94XXXXXXXXX
  final String email;
  final Gender gender;
  final String city;
  final String password;

  const RegisterDraft({
    required this.fullName,
    required this.phone,
    required this.email,
    required this.gender,
    required this.city,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'full_name': fullName,
        'phone': phone,
        'email': email,
        'password': password,
        'gender': gender.apiValue,
        if (city.trim().isNotEmpty) 'city_location': city.trim(),
      };
}

enum AuthFailureType {
  accountNotFound,
  invalidCredentials,
  conflict,
  validation,
  network,
  unknown,
}

class AuthException implements Exception {
  final AuthFailureType type;
  final String message;

  const AuthException(this.type, this.message);

  @override
  String toString() => 'AuthException($type): $message';
}
