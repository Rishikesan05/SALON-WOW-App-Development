import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/widgets/admin_bottom_nav_bar.dart';
import 'package:salon_wow/core/widgets/customer_bottom_nav_bar.dart';
import 'package:salon_wow/features/auth/presentation/widgets/auth_widgets.dart';

void main() {
  group('QA A11y — Accessibility, text scaling & touch targets', () {
    for (final scale in [1.0, 1.3, 1.5]) {
      testWidgets('Auth widgets remain overflow-free at ${scale}x text scale', (tester) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: AuthScaffold(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthHeading(
                      title: 'Welcome back',
                      subtitle: 'Log in to manage your salon appointments.',
                    ),
                    const SizedBox(height: 16),
                    AuthPrimaryButton(label: 'Log in', onPressed: () {}),
                    const SizedBox(height: 12),
                    AuthSecondaryButton(
                      label: 'Try again',
                      icon: Icons.refresh_rounded,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 12),
                    const AuthErrorText(message: 'Incorrect email or password.'),
                    const SizedBox(height: 12),
                    AuthFooterLink(
                      prompt: 'New here?',
                      action: 'Create account',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Primary and secondary auth buttons meet >=48px Material touch target height', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AuthPrimaryButton(label: 'Continue', onPressed: () {}),
                AuthSecondaryButton(label: 'Cancel', onPressed: () {}),
              ],
            ),
          ),
        ),
      );

      final primarySize = tester.getSize(find.byType(AuthPrimaryButton));
      final secondarySize = tester.getSize(find.byType(AuthSecondaryButton));
      expect(primarySize.height, greaterThanOrEqualTo(48));
      expect(secondarySize.height, greaterThanOrEqualTo(48));
    });

    testWidgets('Customer and Admin nav bars meet >=48px height and handle 1.3x text scale', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: Scaffold(
              body: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomerBottomNavBar(currentIndex: 0),
                  AdminBottomNavBar(currentIndex: 0),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.getSize(find.byType(CustomerBottomNavBar)).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(find.byType(AdminBottomNavBar)).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  });
}
