import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import 'widgets/auth_widgets.dart';

/// Screen 10 - request a reset code by email or phone.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _identifierController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  void _sendCode() {
    final raw = _identifierController.text.trim();
    final isEmail = Validators.isEmail(raw);
    final phone = Validators.normalizeLkPhone(raw);
    if (!isEmail && phone == null) {
      setState(() => _error = 'Enter a valid email or phone number.');
      return;
    }
    FocusScope.of(context).unfocus();
    context.push(
      '/verify-reset',
      extra: Validators.normalizeIdentifier(raw),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AuthLogo(size: 64)),
          const SizedBox(height: 28),
          const AuthHeading(
            title: 'Forgot password?',
            subtitle:
                'Enter your email or phone number and we\'ll send a code to reset your password.',
            titleSize: 26,
            subtitleMaxWidth: 315,
          ),
          const SizedBox(height: 32),
          AuthTextField(
            label: 'Email or phone number',
            controller: _identifierController,
            hintText: 'e.g. +94 77 123 4567 or name@gmail.com',
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            hasError: _error != null,
            onSubmitted: (_) => _sendCode(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            suffix: _error != null
                ? const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: AppColors.errorMaterial,
                    ),
                  )
                : null,
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            AuthErrorText(message: _error!),
          ],
          const SizedBox(height: 20),
          AuthPrimaryButton(label: 'Send code', onPressed: _sendCode),
          const SizedBox(height: 24),
          AuthFooterLink(
            prompt: 'Remember password?',
            action: 'Log in',
            onTap: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
