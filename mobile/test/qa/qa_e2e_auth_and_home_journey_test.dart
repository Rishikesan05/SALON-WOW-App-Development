import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/auth/application/auth_providers.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/auth/data/auth_repository.dart';
import 'package:salon_wow/features/auth/presentation/widgets/auth_widgets.dart';

class _JourneyAuthRepo extends AuthRepository {
  bool failNotFound = false;
  bool failWrongPassword = false;
  int loginCalls = 0;
  int registerCalls = 0;
  int resetCalls = 0;

  _JourneyAuthRepo() : super(ApiClient());

  static const _session = AuthSession(
    accessToken: 'journey-access',
    refreshToken: 'journey-refresh',
    user: AuthUser(
      userId: 'u-e2e',
      fullName: 'Rishikesan Kumar',
      phone: '+94771234567',
      email: 'rishikesan.wow@gmail.com',
      role: 'CUSTOMER',
      aiCredits: 2,
      loyaltyPoints: 1250,
      loyaltyTier: 'GOLD',
    ),
  );

  @override
  Future<AuthSession> login({required String identifier, required String password}) async {
    loginCalls++;
    if (failNotFound) {
      throw const AuthException(AuthFailureType.accountNotFound, 'Account not found');
    }
    if (failWrongPassword) {
      throw const AuthException(AuthFailureType.invalidCredentials, 'Invalid credentials');
    }
    return _session;
  }

  @override
  Future<AuthSession> register(RegisterDraft draft) async {
    registerCalls++;
    return _session;
  }

  @override
  Future<void> resetPassword({required String identifier, required String newPassword}) async {
    resetCalls++;
  }
}

void main() {
  testWidgets(
      'QA E2E — Onboarding -> Register -> OTP error/resend/verify -> Account Created -> Home',
      (tester) async {
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = _JourneyAuthRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(routerConfig: createAppRouter(initialLocation: '/')),
      ),
    );

    // 01 Splash -> 02 Get Started
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);

    // 02 Get Started -> 03 Auth Choice
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);

    // 03 Auth Choice -> 07 Register
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final regFields = find.byType(TextField);
    await tester.enterText(regFields.at(0), 'Rishikesan Kumar');
    await tester.enterText(regFields.at(1), '77 123 4567');
    await tester.enterText(regFields.at(2), 'rishikesan.wow@gmail.com');
    await tester.enterText(regFields.at(3), 'Belihuloya');
    await tester.enterText(regFields.at(4), 'Wow@12345');
    await tester.tap(find.text('Male'));
    await tester.pump();
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();

    // 08 Verify Phone: wrong code -> resend -> valid demo code
    expect(find.text('Verify phone number'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('otp_hidden_field')), '999999');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect code. Please try again.'), findsOneWidget);

    await tester.tap(find.text('Resend code'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('otp_hidden_field')), '123456');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();

    // 09 Account Created -> 15 Customer Home
    expect(repo.registerCalls, 1);
    expect(find.text('Account Created'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Book an Appointment'), findsOneWidget);
    expect(find.text('1,250 pts'), findsOneWidget);
  });

  testWidgets('QA E2E — Login 404 -> Account Not Found -> Try again -> Login recovery',
      (tester) async {
    tester.view.physicalSize = const Size(430, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = _JourneyAuthRepo()..failNotFound = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(routerConfig: createAppRouter(initialLocation: '/login')),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'missing@gmail.com');
    await tester.enterText(fields.at(1), 'Wow@12345');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Account not found'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    // Recovery: account now exists
    repo.failNotFound = false;
    final retryFields = find.byType(TextField);
    await tester.enterText(retryFields.at(0), 'rishikesan.wow@gmail.com');
    await tester.enterText(retryFields.at(1), 'Wow@12345');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(repo.loginCalls, 2);
    expect(find.text('Book an Appointment'), findsOneWidget);
  });
}
