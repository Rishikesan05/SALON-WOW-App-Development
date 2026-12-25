import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'widgets/auth_widgets.dart';

/// Screen 06 - shown when the login identifier has no matching account.
class AccountNotFoundScreen extends StatelessWidget {
  const AccountNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AuthLogo(size: 88)),
          const SizedBox(height: 36),
          const AuthHeading(
            title: 'Account not found',
            subtitle:
                'We couldn\'t find an account with those details. Try again or register.',
            titleSize: 26,
            subtitleMaxWidth: 300,
          ),
          const SizedBox(height: 32),
          AuthPrimaryButton(
            label: 'Create account',
            onPressed: () => context.go('/register'),
          ),
          const SizedBox(height: 12),
          AuthSecondaryButton(
            label: 'Try again',
            icon: Icons.refresh_rounded,
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/login');
              }
            },
          ),
        ],
      ),
    );
  }
}
