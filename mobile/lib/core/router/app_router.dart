import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/onboarding/presentation/auth_choice_screen.dart';
import '../../features/onboarding/presentation/get_started_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';

/// Application router configuration.
///
/// Route naming convention:
///   /               - Splash screen (Screen 01)
///   /get-started    - Getting Started screen (Screen 02)
///   /auth-choice    - Auth Choice screen (Screen 03)
///   /login          - Login & Login Error screen (Screens 04–05)
///
/// Screens 06–15 and downstream customer/admin routes will be wired here next.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/get-started',
      name: 'get-started',
      builder: (context, state) => const GetStartedScreen(),
    ),
    GoRoute(
      path: '/auth-choice',
      name: 'auth-choice',
      builder: (context, state) => const AuthChoiceScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
  ],
);
