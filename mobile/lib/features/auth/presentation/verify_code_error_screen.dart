import 'package:flutter/widgets.dart';
import 'verify_reset_screen.dart';

/// Screen 12 - dedicated invalid/expired OTP error state screen for Password
/// Reset verification (`5 3 1 0 4 9` red pin boxes + "Try again ->" CTA).
class VerifyCodeErrorScreen extends StatelessWidget {
  final String identifier;
  final String initialCode;
  final String errorMessage;

  const VerifyCodeErrorScreen({
    super.key,
    this.identifier = '+94771234567',
    this.initialCode = '531049',
    this.errorMessage = 'Incorrect code. Please try again.',
  });

  @override
  Widget build(BuildContext context) {
    return VerifyResetScreen(
      identifier: identifier,
      initialCode: initialCode,
      initialError: errorMessage,
    );
  }
}
