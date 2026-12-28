import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/presentation/widgets/auth_widgets.dart';

void main() {
  group('QA — Shared Auth widgets compact viewport smoke tests (320px)', () {
    testWidgets('renders AuthScaffold, heading, buttons, error text and footer link without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var primaryTapped = false;
      var secondaryTapped = false;
      var footerTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: AuthScaffold(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: AuthLogo(size: 64, badge: AuthCheckBadge())),
                const SizedBox(height: 16),
                const AuthHeading(
                  title: 'QA Smoke Test',
                  subtitle: 'Validating compact mobile layout rendering.',
                ),
                const SizedBox(height: 16),
                AuthPrimaryButton(
                  label: 'Continue',
                  onPressed: () => primaryTapped = true,
                ),
                const SizedBox(height: 12),
                AuthPrimaryButton(
                  label: 'Saving',
                  loading: true,
                  onPressed: () => primaryTapped = true,
                ),
                const SizedBox(height: 12),
                AuthSecondaryButton(
                  label: 'Cancel',
                  icon: Icons.close_rounded,
                  onPressed: () => secondaryTapped = true,
                ),
                const SizedBox(height: 12),
                const AuthErrorText(message: 'Validation failed on compact screen'),
                const SizedBox(height: 12),
                AuthFooterLink(
                  prompt: 'Need help?',
                  action: 'Log in',
                  onTap: () => footerTapped = true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Continue'));
      await tester.tap(find.text('Cancel'));
      await tester.tap(find.text('Log in'));
      expect(primaryTapped, isTrue);
      expect(secondaryTapped, isTrue);
      expect(footerTapped, isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
