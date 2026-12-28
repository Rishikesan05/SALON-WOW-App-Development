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
import '../../features/booking/data/booking_models.dart';
import '../../features/booking/presentation/booking_confirmed_screen.dart';
import '../../features/booking/presentation/booking_summary_screen.dart';
import '../../features/booking/presentation/customer_bookings_screen.dart';
import '../../features/booking/presentation/select_date_time_screen.dart';
import '../../features/booking/presentation/select_stylist_screen.dart';
import '../../features/home/presentation/customer_home_screen.dart';
import '../../features/onboarding/presentation/auth_choice_screen.dart';
import '../../features/onboarding/presentation/get_started_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/services/data/service_models.dart';
import '../../features/services/presentation/customer_services_screen.dart';
import '../../features/services/presentation/admin_services_management_screen.dart';
import '../../features/stylists/presentation/admin_stylist_management_screen.dart';
import '../../features/schedule/presentation/admin_block_schedule_screen.dart';
import '../../features/admin_loyalty/admin_loyalty_routes.dart';
import '../../features/admin_notifications/admin_notifications_routes.dart';
import '../../features/admin_profile/admin_profile_routes.dart';
import '../../features/offers/presentation/admin_offers_management_screen.dart';
import '../../features/admin_appointments/presentation/admin_appointments_dashboard_screen.dart';
import '../../features/customer_offers/customer_offers_routes.dart';
import '../../features/ai_recommend/ai_recommend_routes.dart';
import '../../features/customer_profile/customer_profile_routes.dart';
import '../../features/customer_notifications/customer_notifications_routes.dart';
import '../../features/admin_home/admin_home_routes.dart';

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
///   /services               - Customer Services (Screen 21)
///   /booking/select-stylist - Select Stylist (Screen 16)
///   /booking/select-slot    - Select Date & Time (Screen 22, needs SalonService)
///   /booking/summary     - Booking Summary (Screen 23, needs BookingDraft)
///   /booking/confirmed   - Booking Confirmed (Screen 24, needs CustomerAppointment)
///   /bookings            - Customer My Bookings
///   /admin/services       - Admin Customise Services
///   /admin/schedule-blocks - Admin Block Schedule
///   /admin/stylists       - Admin Stylist Management
///   /admin/offers         - Admin Customise Offers
///   /admin/appointments   - Admin Appointments Dashboard
///   /admin/home           - Admin Studio Home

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
    GoRoute(
      path: '/booking/select-stylist',
      name: 'booking-select-stylist',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const SelectStylistScreen(),
      ),
    ),
    GoRoute(
      path: '/booking/select-slot',
      name: 'booking-select-slot',
      redirect: (context, state) =>
          state.extra is SalonService ? null : '/services',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: SelectDateTimeScreen(service: state.extra! as SalonService),
      ),
    ),
    GoRoute(
      path: '/booking/summary',
      name: 'booking-summary',
      redirect: (context, state) =>
          state.extra is BookingDraft ? null : '/services',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: BookingSummaryScreen(draft: state.extra! as BookingDraft),
      ),
    ),
    GoRoute(
      path: '/booking/confirmed',
      name: 'booking-confirmed',
      redirect: (context, state) =>
          state.extra is CustomerAppointment ? null : '/home',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: BookingConfirmedScreen(
          appointment: state.extra! as CustomerAppointment,
        ),
      ),
    ),
    GoRoute(
      path: '/bookings',
      name: 'bookings',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const CustomerBookingsScreen(),
      ),
    ),
        GoRoute(
      path: '/admin/services',
      name: 'admin-services',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const AdminServicesManagementScreen(),
      ),
    ),
            GoRoute(
      path: '/admin/schedule-blocks',
      name: 'admin-schedule-blocks',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const AdminBlockScheduleScreen(),
      ),
    ),
    GoRoute(
      path: '/admin/stylists',
      name: 'admin-stylists',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const AdminStylistManagementScreen(),
      ),
    ),
        GoRoute(
      path: '/admin/offers',
      name: 'admin-offers',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const AdminOffersManagementScreen(),
      ),
    ),
        GoRoute(
      path: '/admin/appointments',
      name: 'admin-appointments',
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const AdminAppointmentsDashboardScreen(),
      ),
    ),
    ...adminHomeRoutes,
    ...adminProfileRoutes,
    ...adminLoyaltyRoutes,
    ...adminNotificationRoutes,
    ...customerOffersRoutes,
    ...aiRecommendRoutes,
    ...customerProfileRoutes,
    ...customerNotificationRoutes,
  ],
);

final GoRouter appRouter = createAppRouter();
