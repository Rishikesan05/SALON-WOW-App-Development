import 'package:go_router/go_router.dart';
import 'presentation/admin_notifications_screen.dart';

/// Modular GoRouter entry for Admin Notifications & Broadcast Center.
final List<GoRoute> adminNotificationRoutes = [
  GoRoute(
    path: '/admin/notifications',
    name: 'admin-notifications',
    builder: (context, state) => const AdminNotificationsScreen(),
  ),
];
