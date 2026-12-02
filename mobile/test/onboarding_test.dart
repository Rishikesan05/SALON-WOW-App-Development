import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/onboarding/presentation/auth_choice_screen.dart';
import 'package:salon_wow/features/onboarding/presentation/get_started_screen.dart';
import 'package:salon_wow/features/onboarding/presentation/splash_screen.dart';

void main() {
  testWidgets('SplashScreen displays brand tagline and Crafted Care footer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.text('Unlock your best look'), findsOneWidget);
    expect(find.text('SALON WOW'), findsOneWidget);
    expect(find.text('SRI LANKA'), findsOneWidget);
    expect(find.text('Crafted Care'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('GetStartedScreen renders welcome copy, CTA, and login text', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: GetStartedScreen()));

    expect(find.text('WELCOME TO SALON WOW'), findsOneWidget);
    expect(find.text('Unlock your\nbest look'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('AuthChoiceScreen renders location pill and auth buttons', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AuthChoiceScreen()));

    expect(find.text('PAMBAHINNA'), findsOneWidget);
    expect(find.text('Welcome to Salon WOW'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });
}
