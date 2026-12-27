import 'package:go_router/go_router.dart';
import 'presentation/customer_notifications_screen.dart';

/// Modular GoRouter entry for Customer Notifications.
final List<GoRoute> customerNotificationRoutes = [
  GoRoute(
    path: '/notifications',
    name: 'customer-notifications',
    builder: (context, state) => const CustomerNotificationsScreen(),
  ),
];
