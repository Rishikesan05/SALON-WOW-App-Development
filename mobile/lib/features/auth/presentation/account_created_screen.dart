import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'widgets/auth_widgets.dart';

/// Screen 09 - registration success.
class AccountCreatedScreen extends StatelessWidget {
  const AccountCreatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: AuthLogo(size: 80, badge: AuthCheckBadge()),
          ),
          const SizedBox(height: 32),
          const AuthHeading(
            title: 'Account Created',
            subtitle:
                'Your Salon WOW account has been successfully created. Welcome to the studio.',
          ),
          const SizedBox(height: 32),
          AuthPrimaryButton(
            label: 'Continue',
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
    );
  }
}
