import 'package:go_router/go_router.dart';
import 'presentation/admin_home_screen.dart';

/// Modular GoRouter entry for Admin Studio Home.
final List<GoRoute> adminHomeRoutes = [
  GoRoute(
    path: '/admin/home',
    name: 'admin-home',
    builder: (context, state) => const AdminHomeScreen(),
  ),
];