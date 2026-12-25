import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/core/utils/validators.dart';
import 'package:salon_wow/features/auth/application/auth_providers.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/auth/data/auth_repository.dart';
import 'package:salon_wow/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:salon_wow/features/home/presentation/widgets/home_top_sections.dart';

const _user = AuthUser(
  userId: 'u1',
  fullName: 'Rishikesan Kumar',
  phone: '+94771234567',
  email: 'rishikesan@gmail.com',
  role: 'CUSTOMER',
  aiCredits: 2,
  loyaltyPoints: 1250,
  loyaltyTier: 'GOLD',
);

const _session = AuthSession(
  accessToken: 'access',
  refreshToken: 'refresh',
  user: _user,
);

/// In-memory stand-in so widget tests never touch the network.
class _FakeAuthRepository extends AuthRepository {
  AuthException? loginError;
  String? lastResetIdentifier;
  String? lastResetPassword;
  RegisterDraft? lastRegistered;

  _FakeAuthRepository() : super(ApiClient());

  @override
  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    if (loginError != null) throw loginError!;
    return _session;
  }

  @override
  Future<AuthSession> register(RegisterDraft draft) async {
    lastRegistered = draft;
    return _session;
  }

  @override
  Future<void> resetPassword({
    required String identifier,
    required String newPassword,
  }) async {
    lastResetIdentifier = identifier;
    lastResetPassword = newPassword;
  }
}

Future<void> _pumpApp(
  WidgetTester tester,
  _FakeAuthRepository repo, {
  required String location,
}) async {
  tester.view.physicalSize = const Size(430, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: location),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _enterOtp(WidgetTester tester, String code) async {
  await tester.enterText(find.byKey(const Key('otp_hidden_field')), code);
  await tester.pump();
}

void main() {
  group('Validators', () {
    test('normalizes Sri Lankan phone numbers to +94 format', () {
      expect(Validators.normalizeLkPhone('77 123 4567'), '+94771234567');
      expect(Validators.normalizeLkPhone('077 123 4567'), '+94771234567');
      expect(Validators.normalizeLkPhone('+94 77 123 4567'), '+94771234567');
      expect(Validators.normalizeLkPhone('12345'), isNull);
      expect(Validators.formatLkPhone('+94771234567'), '+94 77 123 4567');
    });

    test('only @gmail.com addresses are accepted for registration', () {
      expect(Validators.isGmail('kasun@gmail.com'), isTrue);
      expect(Validators.isGmail('kasun@yahoo.com'), isFalse);
    });

    test('password rules require 8 chars and a number or symbol', () {
      expect(Validators.isStrongPassword('abcdefgh'), isFalse);
      expect(Validators.isStrongPassword('abc123'), isFalse);
      expect(Validators.isStrongPassword('Wow@12345'), isTrue);
    });
  });

  group('LoyaltyProgress', () {
    test('matches backend tier thresholds', () {
      expect(LoyaltyProgress.fromPoints(100).tierLabel, 'Silver');
      expect(LoyaltyProgress.fromPoints(500).tierLabel, 'Gold');
      expect(LoyaltyProgress.fromPoints(1250).pointsToNext, 250);
      expect(LoyaltyProgress.fromPoints(1500).tierLabel, 'Platinum');
    });
  });

  testWidgets('Login success navigates to Customer Home with session data',
      (tester) async {
    await _pumpApp(tester, _FakeAuthRepository(), location: '/login');

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'rishikesan@gmail.com');
    await tester.enterText(fields.at(1), 'Wow@12345');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Rishikesan'), findsOneWidget);
    expect(find.text('1,250 pts'), findsOneWidget);
    expect(find.text('Gold Member'), findsOneWidget);
    expect(find.text('250 pts to Platinum'), findsOneWidget);
    expect(find.text('2 CREDITS AVAILABLE'), findsOneWidget);
    expect(find.text('Book an Appointment'), findsOneWidget);
  });

  testWidgets('Login with unknown account opens Account Not Found (Screen 06)',
      (tester) async {
    final repo = _FakeAuthRepository()
      ..loginError = const AuthException(
        AuthFailureType.accountNotFound,
        'Account not found',
      );
    await _pumpApp(tester, repo, location: '/login');

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'nobody@gmail.com');
    await tester.enterText(fields.at(1), 'Wow@12345');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Account not found'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(
      find.text('Create an account to book your appointments'),
      findsOneWidget,
    );
  });

  testWidgets('Login with wrong password shows credential error',
      (tester) async {
    final repo = _FakeAuthRepository()
      ..loginError = const AuthException(
        AuthFailureType.invalidCredentials,
        'Invalid credentials',
      );
    await _pumpApp(tester, repo, location: '/login');

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'rishikesan@gmail.com');
    await tester.enterText(fields.at(1), 'wrongpass');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Check your credentials and try again'), findsOneWidget);
    expect(
      find.text('Incorrect email/phone number or password.'),
      findsOneWidget,
    );
  });

  testWidgets('Register validates fields before continuing', (tester) async {
    await _pumpApp(tester, _FakeAuthRepository(), location: '/register');

    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(
      find.text('Enter a valid Sri Lankan mobile number (9 digits).'),
      findsOneWidget,
    );
    expect(find.text('Only @gmail.com addresses are allowed.'), findsOneWidget);
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Register -> verify phone -> account created -> home (Screens 07-09, 15)',
      (tester) async {
    final repo = _FakeAuthRepository();
    await _pumpApp(tester, repo, location: '/register');

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Rishikesan Kumar');
    await tester.enterText(fields.at(1), '77 123 4567');
    await tester.enterText(fields.at(2), 'rishikesan@gmail.com');
    await tester.enterText(fields.at(3), 'Belihuloya');
    await tester.enterText(fields.at(4), 'Wow@12345');
    await tester.tap(find.text('Male'));
    await tester.pump();
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text('Verify phone number'), findsOneWidget);
    expect(find.text('+94 77 123 4567'), findsOneWidget);

    // Wrong code keeps the user on the screen with an error.
    await _enterOtp(tester, '000000');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect code. Please try again.'), findsOneWidget);
    expect(repo.lastRegistered, isNull);

    // Correct (demo) code creates the account.
    await _enterOtp(tester, '123456');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();

    expect(repo.lastRegistered?.phone, '+94771234567');
    expect(repo.lastRegistered?.gender, Gender.male);
    expect(repo.lastRegistered?.email, 'rishikesan@gmail.com');
    expect(find.text('Account Created'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Book an Appointment'), findsOneWidget);
  });

  testWidgets(
      'Forgot password flow resets password (Screens 10-14)', (tester) async {
    final repo = _FakeAuthRepository();
    await _pumpApp(tester, repo, location: '/forgot-password');

    // Screen 10 validation
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email or phone number.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Rishikesan@Gmail.com');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();

    // Screen 11
    expect(find.text('Verify your account'), findsOneWidget);
    expect(find.text('rishikesan@gmail.com'), findsOneWidget);
    expect(find.byKey(const Key('reset_countdown')), findsOneWidget);

    // Screen 12 (wrong code error state)
    await _enterOtp(tester, '111111');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Verify code'), findsOneWidget);
    expect(find.text('Incorrect code. Please try again.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.byType(AuthPrimaryButton)); // "Try again" resets
    await tester.pumpAndSettle();
    expect(find.text('Verify your account'), findsOneWidget);

    await _enterOtp(tester, '123456');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();

    // Screen 13
    expect(find.text('Create new password'), findsOneWidget);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'abc');
    await tester.enterText(fields.at(1), 'abc');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();
    expect(
      find.text('Use at least 8 characters with a number or symbol.'),
      findsOneWidget,
    );

    await tester.enterText(fields.at(0), 'Wow@12345');
    await tester.enterText(fields.at(1), 'Wow@54321');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(fields.at(1), 'Wow@12345');
    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();

    // Screen 14
    expect(repo.lastResetIdentifier, 'rishikesan@gmail.com');
    expect(repo.lastResetPassword, 'Wow@12345');
    expect(find.text('Password updated'), findsOneWidget);

    await tester.tap(find.byType(AuthPrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets(
    'Screen 12 VerifyCodeErrorScreen route renders invalid OTP state and recovers via Try again',
    (tester) async {
      await _pumpApp(
        tester,
        _FakeAuthRepository(),
        location: '/verify-reset-error',
      );

      expect(find.text('Verify code'), findsOneWidget);
      expect(find.text('Incorrect code. Please try again.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Resend code'), findsOneWidget);

      await tester.tap(find.byType(AuthPrimaryButton));
      await tester.pumpAndSettle();

      expect(find.text('Verify your account'), findsOneWidget);
    },
  );
}
