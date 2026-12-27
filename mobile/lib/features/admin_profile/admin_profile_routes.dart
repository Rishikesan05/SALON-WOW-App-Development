import 'package:go_router/go_router.dart';
import 'presentation/admin_profile_screen.dart';
import 'presentation/admin_salon_settings_screen.dart';

/// Modular GoRouter entries for Admin Profile, Salon Settings, and Policy Editor.
final List<GoRoute> adminProfileRoutes = [
  GoRoute(
    path: '/admin/profile',
    name: 'admin-profile',
    builder: (context, state) => const AdminProfileScreen(),
  ),
  GoRoute(
    path: '/admin/salon-settings',
    name: 'admin-salon-settings',
    builder: (context, state) => const AdminSalonSettingsScreen(),
  ),
  GoRoute(
    path: '/admin/policies',
    name: 'admin-policies',
    builder: (context, state) => const AdminPolicyEditorScreen(),
  ),
];
