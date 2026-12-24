import 'package:flutter/foundation.dart';

/// API configuration constants.
/// Automatically selects localhost for Web/Desktop/iOS and 10.0.2.2 for Android emulator.
abstract class ApiConstants {
  // ─── Development ───
  // Web, Desktop, and iOS simulator reach host localhost directly.
  // Android emulator uses 10.0.2.2 to reach host machine's localhost.
  // Physical device: replace with your machine's LAN IP (e.g., http://192.168.x.x:3000/api).
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  // ─── Production ───
  // Uncomment and use the Render-hosted URL for production builds.
  // static const String baseUrl = 'https://salon-wow-api.onrender.com/api';

  // ─── Timeouts ───
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
