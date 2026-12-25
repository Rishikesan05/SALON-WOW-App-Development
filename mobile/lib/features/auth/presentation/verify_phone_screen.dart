import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../application/auth_providers.dart';
import '../data/auth_models.dart';
import 'widgets/auth_widgets.dart';
import 'widgets/otp_input.dart';

/// Screen 08 - verify the phone number, then create the account.
class VerifyPhoneScreen extends ConsumerStatefulWidget {
  final RegisterDraft draft;

  const VerifyPhoneScreen({super.key, required this.draft});

  @override
  ConsumerState<VerifyPhoneScreen> createState() => _VerifyPhoneScreenState();
}

class _VerifyPhoneScreenState extends ConsumerState<VerifyPhoneScreen> {
  final _codeController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_submitting) return;
    final code = _codeController.text;
    if (code.length != 6) {
      setState(() => _error = 'Enter the 6-digit code.');
      return;
    }
    if (code != kDemoOtpCode) {
      setState(() => _error = 'Incorrect code. Please try again.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final session =
          await ref.read(authRepositoryProvider).register(widget.draft);
      ref.read(sessionProvider.notifier).setSession(session);
      if (!mounted) return;
      context.go('/account-created');
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _resend() {
    _codeController.clear();
    setState(() => _error = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          kDebugMode ? 'Code resent (demo code: $kDemoOtpCode)' : 'Code resent',
        ),
      ),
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
          const Center(child: AuthLogo(size: 80)),
          const SizedBox(height: 32),
          const AuthHeading(
            title: 'Verify phone number',
            subtitle: 'We sent a 6-digit verification code to',
            titleSize: 26,
          ),
          const SizedBox(height: 12),
          Center(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/register');
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6EFE2),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.smartphone_rounded,
                        size: 16,
                        color: AppColors.goldMuted,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        Validators.formatLkPhone(widget.draft.phone),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.edit_outlined,
                        size: 15,
                        color: AppColors.accent,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          OtpInput(
            controller: _codeController,
            hasError: _error != null,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            AuthErrorText(message: _error!, centered: true),
          ],
          const SizedBox(height: 28),
          AuthPrimaryButton(
            label: 'Verify',
            loading: _submitting,
            onPressed: _verify,
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Didn\'t receive the code?',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.neutralSubtext,
              ),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: _resend,
              child: Text(
                'Resend code',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          if (kDebugMode)
            Center(
              child: Text(
                'Demo code: $kDemoOtpCode',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppColors.textLight,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
