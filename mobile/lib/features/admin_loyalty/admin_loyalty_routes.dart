import 'package:go_router/go_router.dart';
import 'presentation/admin_wow_points_screen.dart';

/// Modular GoRouter entry for Admin WOW Points & Customer Directory.
final List<GoRoute> adminLoyaltyRoutes = [
  GoRoute(
    path: '/admin/wow-points',
    name: 'admin-wow-points',
    builder: (context, state) => const AdminWowPointsScreen(),
  ),
];
