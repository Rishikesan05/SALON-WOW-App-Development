/// API configuration constants.
/// Defaults to the live Render-hosted backend so all team members and physical
/// devices can run the Flutter app directly without a local backend/database.
abstract class ApiConstants {
  // Optional compile-time override for local backend development:
  // flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static const String _productionBaseUrl =
      'https://salon-wow-api.onrender.com/api';

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    return _productionBaseUrl;
  }

  // ─── Stylist Endpoints ───
  static const String stylists = '/stylists';
  static String stylistById(String id) => '/stylists/$id';
  static String stylistAvailability(String id) => '/stylists/$id/availability';
  static const String stylistSlotCheck = '/stylists/slots/check';

  // ─── AI Hair Recommendation Endpoints ───
  static const String aiValidateFace = '/ai/validate-face';
  static const String aiRecommend = '/ai/recommend';
  static const String aiTryOn = '/ai/try-on';

  // ─── Timeouts (accommodates Render free-tier cold starts) ───
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);
}
