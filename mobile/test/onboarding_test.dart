import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/auth/presentation/login_screen.dart';

GoRouter _createTestRouter({String initialLocation = '/'}) =>
    createAppRouter(initialLocation: initialLocation);

void main() {
  testWidgets(
    'Screen 01 SplashScreen displays brand tagline, footer, and navigates to GetStartedScreen',
    (WidgetTester tester) async {
      final router = _createTestRouter(initialLocation: '/');
      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );

      expect(find.text('Unlock your best look'), findsOneWidget);
      expect(find.text('SALON WOW'), findsOneWidget);
      expect(find.text('SRI LANKA'), findsOneWidget);
      expect(find.text('Crafted Care'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(find.text('WELCOME TO SALON WOW'), findsOneWidget);
    },
  );

  testWidgets(
    'Screen 02 GetStartedScreen renders copy and CTA navigates to AuthChoiceScreen',
    (WidgetTester tester) async {
      final router = _createTestRouter(initialLocation: '/get-started');
      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );

      expect(find.text('WELCOME TO SALON WOW'), findsOneWidget);
      expect(find.text('Unlock your\nbest look'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('PAMBAHINNA'), findsOneWidget);
      expect(find.text('Welcome to Salon WOW'), findsOneWidget);
    },
  );

  testWidgets(
    'Screen 03 AuthChoiceScreen renders location pill, actions, and navigates to LoginScreen',
    (WidgetTester tester) async {
      final router = _createTestRouter(initialLocation: '/auth-choice');
      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );

      expect(find.text('PAMBAHINNA'), findsOneWidget);
      expect(find.text('Welcome to Salon WOW'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);

      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.text('Create an account to book your appointments'),
          findsOneWidget);
      expect(find.text('Full name'), findsOneWidget);

      router.go('/auth-choice');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
    },
  );

  testWidgets(
    'LoginScreen renders fields and validates empty submission without overflow',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())),
      );

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Email or phone number'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);

      await tester.tap(find.text('Log in'));
      await tester.pump();

      expect(
        find.text('Check your credentials and try again'),
        findsOneWidget,
      );
    },
  );
}
