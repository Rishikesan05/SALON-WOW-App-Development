import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../onboarding/presentation/widgets/arrow_right_icon.dart';
import 'widgets/auth_widgets.dart';
import 'widgets/otp_input.dart';

/// Screens 11-12 - enter the 6-digit reset code (with expiry countdown).
/// A wrong or expired code switches the screen into its error state
/// ("Verify code" / "Try again").
class VerifyResetScreen extends StatefulWidget {
  /// Email (lower-case) or phone (+94XXXXXXXXX) the code was "sent" to.
  final String identifier;
  final String? initialCode;
  final String? initialError;

  const VerifyResetScreen({
    super.key,
    required this.identifier,
    this.initialCode,
    this.initialError,
  });

  @override
  State<VerifyResetScreen> createState() => _VerifyResetScreenState();
}

class _VerifyResetScreenState extends State<VerifyResetScreen> {
  static const int _expirySeconds = 60;

  late final TextEditingController _codeController;
  Timer? _timer;
  int _secondsLeft = _expirySeconds;
  String? _error;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.initialCode ?? '');
    _error = widget.initialError;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = _expirySeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
      }
      setState(() => _secondsLeft = _secondsLeft - 1 < 0 ? 0 : _secondsLeft - 1);
    });
  }

  String get _countdown {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get _displayIdentifier => widget.identifier.contains('@')
      ? widget.identifier
      : Validators.formatLkPhone(widget.identifier);

  void _verify() {
    if (_error != null) {
      // "Try again" - clear and let the user re-enter the code.
      setState(() {
        _error = null;
        _codeController.clear();
      });
      return;
    }
    final code = _codeController.text;
    if (_secondsLeft == 0) {
      setState(() => _error = 'Code expired. Please resend a new code.');
      return;
    }
    if (code.length != 6 || code != kDemoOtpCode) {
      setState(() => _error = 'Incorrect code. Please try again.');
      return;
    }
    context.go('/create-new-password', extra: widget.identifier);
  }

  void _resend() {
    _codeController.clear();
    setState(() => _error = null);
    _startTimer();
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
    final hasError = _error != null;
    return AuthScaffold(
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AuthLogo(size: 64)),
          const SizedBox(height: 28),
          AuthHeading(
            title: hasError ? 'Verify code' : 'Verify your account',
            subtitle: hasError
                ? 'Enter the security code sent to $_displayIdentifier'
                : 'Enter the 6-digit code sent to',
            titleSize: 26,
          ),
          if (!hasError) ...[
            const SizedBox(height: 10),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6EFE2),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.identifier.contains('@')
                          ? Icons.mail_outline_rounded
                          : Icons.smartphone_rounded,
                      size: 16,
                      color: AppColors.goldMuted,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _displayIdentifier,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 28),
          OtpInput(
            controller: _codeController,
            hasError: hasError,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 10),
          if (hasError)
            AuthErrorText(message: _error!, centered: true)
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Code expires in ',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.neutralSubtext,
                  ),
                ),
                Text(
                  _countdown,
                  key: const Key('reset_countdown'),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 28),
          AuthPrimaryButton(
            label: hasError ? 'Try again' : 'Verify code',
            trailing: const ArrowRightIcon(),
            onPressed: _verify,
          ),
          const SizedBox(height: 20),
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!hasError)
                  Text(
                    'Didn\'t receive code? ',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: AppColors.neutralSubtext,
                    ),
                  ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _resend,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Resend code',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
