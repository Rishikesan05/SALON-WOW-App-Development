import 'package:go_router/go_router.dart';
import 'presentation/customer_profile_screens.dart';

/// Modular GoRouter entries for Customer Profile (Screens 28-33):
///   /profile          - Customer Profile (Screen 28, Logout modal Screen 33)
///   /profile/edit     - Edit Profile (Screen 29)
///   /profile/settings - Settings & Preferences (Screen 30)
///   /profile/delete   - Delete Account (Screen 31)
///   /profile/privacy  - Privacy Policy (Screen 32)
final List<GoRoute> customerProfileRoutes = [
  GoRoute(
    path: '/profile',
    name: 'customer-profile',
    builder: (context, state) => const CustomerProfileScreen(),
  ),
  GoRoute(
    path: '/profile/edit',
    name: 'customer-profile-edit',
    builder: (context, state) => const EditProfileScreen(),
  ),
  GoRoute(
    path: '/profile/settings',
    name: 'customer-profile-settings',
    builder: (context, state) => const SettingsPreferencesScreen(),
  ),
  GoRoute(
    path: '/profile/privacy',
    name: 'customer-profile-privacy',
    builder: (context, state) => const PrivacyPolicyScreen(),
  ),
  GoRoute(
    path: '/profile/delete',
    name: 'customer-profile-delete',
    builder: (context, state) => const DeleteAccountScreen(),
  ),
];
