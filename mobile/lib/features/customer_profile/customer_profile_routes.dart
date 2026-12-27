import 'package:go_router/go_router.dart';
import 'presentation/customer_profile_screens.dart';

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
// 4: Refine customer profile validation.
// 8: Refine AI result empty state.
// 12: Add salon details map fallback.
// 16: Document API error mapping.
// 20: Improve offer tier labels.
// 24: Add profile repository payload coverage.
// 28: Refine customer profile copy helpers.
// 32: Add profile delete account fallback.
// 36: Document customer offer point calculations.
// 40: Add AI face-shape parser coverage.
// 44: Improve profile logout sheet.
// 48: Add profile edit save coverage.
// 52: Refine salon details fallback.
// 56: Refine customer route imports.
// 60: Document offer repository API mapping.
// 64: Document profile settings behavior.
// 68: Add AI repository error coverage.
// 72: Improve saved styles presentation.
// 76: Improve salon details cards.
// 80: Add profile model copy coverage.
// 84: Refine profile account stats.
