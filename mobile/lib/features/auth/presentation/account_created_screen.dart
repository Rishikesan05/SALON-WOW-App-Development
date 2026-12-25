import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'widgets/auth_widgets.dart';

/// Screen 09 - registration success confirmation screen.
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
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.92, end: 1.0),
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) {
                return Transform.scale(scale: scale, child: child);
              },
              child: const AuthLogo(size: 80, badge: AuthCheckBadge()),
            ),
          ),
          const SizedBox(height: 32),
          const AuthHeading(
            title: 'Account Created',
            subtitle:
                'Your Salon WOW account has been successfully created. Welcome to the studio.',
            titleSize: 26,
            subtitleMaxWidth: 310,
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
