import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import 'widgets/auth_widgets.dart';

/// Screen 14 - password reset confirmation.
class PasswordUpdatedScreen extends StatelessWidget {
  const PasswordUpdatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: AuthLogo(
              size: 96,
              badge: AuthCheckBadge(color: AppColors.pureBlack),
            ),
          ),
          const SizedBox(height: 32),
          const AuthHeading(
            title: 'Password updated',
            subtitle:
                'Your password has been successfully reset. You can now log in with your new credentials.',
          ),
          const SizedBox(height: 32),
          AuthPrimaryButton(
            label: 'Log in',
            trailing: const Icon(Icons.arrow_forward_rounded,
                size: 18, color: Colors.white),
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
