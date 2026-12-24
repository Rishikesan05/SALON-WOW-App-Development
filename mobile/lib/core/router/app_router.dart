import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/onboarding/presentation/auth_choice_screen.dart';
import '../../features/onboarding/presentation/get_started_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';

CustomTransitionPage<void> _buildFadePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ),
        child: child,
      );
    },
    child: child,
  );
}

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
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const SplashScreen(),
      ),
    ),
    GoRoute(
      path: '/get-started',
      name: 'get-started',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const GetStartedScreen(),
      ),
    ),
    GoRoute(
      path: '/auth-choice',
      name: 'auth-choice',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const AuthChoiceScreen(),
      ),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const LoginScreen(),
      ),
    ),
  ],
);
