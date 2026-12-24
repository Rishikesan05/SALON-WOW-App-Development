import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../application/auth_providers.dart';
import '../data/auth_models.dart';
import 'widgets/auth_widgets.dart';

/// Screen 13 - choose a new password and submit it to `/auth/reset-password`.
class CreateNewPasswordScreen extends ConsumerStatefulWidget {
  final String identifier;

  const CreateNewPasswordScreen({super.key, required this.identifier});

  @override
  ConsumerState<CreateNewPasswordScreen> createState() =>
      _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState
    extends ConsumerState<CreateNewPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final password = _passwordController.text;
    if (!Validators.isStrongPassword(password)) {
      setState(() =>
          _error = 'Use at least 8 characters with a number or symbol.');
      return;
    }
    if (password != _confirmController.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).resetPassword(
            identifier: widget.identifier,
            newPassword: password,
          );
      if (!mounted) return;
      context.go('/password-updated');
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final password = _passwordController.text;
    return AuthScaffold(
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AuthLogo(size: 64)),
          const SizedBox(height: 28),
          const AuthHeading(
            title: 'Create new password',
            subtitle: 'Your new password must be different from previous passwords.',
            titleSize: 26,
          ),
          const SizedBox(height: 28),
          AuthTextField(
            label: 'New password',
            controller: _passwordController,
            hintText: 'Enter new password',
            obscureText: _obscurePassword,
            hasError: _error != null,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() => _error = null),
            suffix: PasswordVisibilityToggle(
              obscured: _obscurePassword,
              onToggle: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          const SizedBox(height: 10),
          _Rule(met: Validators.hasMinLength(password), text: 'At least 8 characters'),
          const SizedBox(height: 6),
          _Rule(
            met: Validators.hasNumberOrSymbol(password),
            text: 'Contains a number or symbol',
          ),
          const SizedBox(height: 18),
          AuthTextField(
            label: 'Confirm password',
            controller: _confirmController,
            hintText: 'Re-enter your password',
            obscureText: _obscureConfirm,
            hasError: _error != null,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            onChanged: (_) => setState(() => _error = null),
            suffix: PasswordVisibilityToggle(
              obscured: _obscureConfirm,
              onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            AuthErrorText(message: _error!),
          ],
          const SizedBox(height: 28),
          AuthPrimaryButton(
            label: 'Reset password',
            loading: _submitting,
            onPressed: _submit,
          ),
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

class _Rule extends StatelessWidget {
  final bool met;
  final String text;

  const _Rule({required this.met, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(left: 4, right: 10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: met ? AppColors.success : AppColors.dotGray,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: met ? AppColors.textPrimary : AppColors.neutralSubtext,
            ),
          ),
        ),
      ],
    );
  }
}
