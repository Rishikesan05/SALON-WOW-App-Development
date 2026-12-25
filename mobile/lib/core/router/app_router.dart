import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/data/auth_models.dart';
import '../../features/auth/presentation/account_created_screen.dart';
import '../../features/auth/presentation/account_not_found_screen.dart';
import '../../features/auth/presentation/create_new_password_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/password_updated_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/verify_code_error_screen.dart';
import '../../features/auth/presentation/verify_phone_screen.dart';
import '../../features/auth/presentation/verify_reset_screen.dart';
import '../../features/home/presentation/customer_home_screen.dart';
import '../../features/onboarding/presentation/auth_choice_screen.dart';
import '../../features/onboarding/presentation/get_started_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/services/presentation/customer_services_screen.dart';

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
///   /                    - Splash screen (Screen 01)
///   /get-started         - Getting Started screen (Screen 02)
///   /auth-choice         - Auth Choice screen (Screen 03)
///   /login               - Login & Login Error screen (Screens 04–05)
///   /account-not-found   - Account Not Found (Screen 06)
///   /register            - Create account (Screen 07)
///   /verify-phone        - Verify phone number (Screen 08, needs RegisterDraft)
///   /account-created     - Account Created (Screen 09)
///   /forgot-password     - Forgot password (Screen 10)
///   /verify-reset        - Verify reset code (Screens 11-12, needs identifier)
///   /verify-reset-error  - Verify code invalid OTP error state (Screen 12)
///   /create-new-password - Create new password (Screen 13, needs identifier)
///   /password-updated    - Password updated (Screen 14)
///   /home                - Customer Home (Screen 15)
///   /services            - Customer Services
GoRouter createAppRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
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
    GoRoute(
      path: '/account-not-found',
      name: 'account-not-found',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const AccountNotFoundScreen(),
      ),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const RegisterScreen(),
      ),
    ),
    GoRoute(
      path: '/verify-phone',
      name: 'verify-phone',
      redirect: (context, state) =>
          state.extra is RegisterDraft ? null : '/register',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: VerifyPhoneScreen(draft: state.extra! as RegisterDraft),
      ),
    ),
    GoRoute(
      path: '/account-created',
      name: 'account-created',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const AccountCreatedScreen(),
      ),
    ),
    GoRoute(
      path: '/forgot-password',
      name: 'forgot-password',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const ForgotPasswordScreen(),
      ),
    ),
    GoRoute(
      path: '/verify-reset',
      name: 'verify-reset',
      redirect: (context, state) =>
          state.extra is String ? null : '/forgot-password',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: VerifyResetScreen(identifier: state.extra! as String),
      ),
    ),
    GoRoute(
      path: '/verify-reset-error',
      name: 'verify-reset-error',
      pageBuilder: (context, state) {
        final identifier = state.extra is String
            ? state.extra! as String
            : (state.uri.queryParameters['identifier'] ?? '+94771234567');
        return _buildFadePage(
          state: state,
          child: VerifyCodeErrorScreen(identifier: identifier),
        );
      },
    ),
    GoRoute(
      path: '/create-new-password',
      name: 'create-new-password',
      redirect: (context, state) =>
          state.extra is String ? null : '/forgot-password',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: CreateNewPasswordScreen(identifier: state.extra! as String),
      ),
    ),
    GoRoute(
      path: '/password-updated',
      name: 'password-updated',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const PasswordUpdatedScreen(),
      ),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const CustomerHomeScreen(),
      ),
    ),
    GoRoute(
      path: '/services',
      name: 'services',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const CustomerServicesScreen(),
      ),
    ),
  ],
);

final GoRouter appRouter = createAppRouter();
