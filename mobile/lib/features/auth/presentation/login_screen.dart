import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../onboarding/presentation/widgets/arrow_right_icon.dart';
import '../application/auth_providers.dart';
import '../data/auth_models.dart';

/// Screen 04 (Login) and Screen 05 (Login Error) matching Figma frames
/// `10:162` and `12:213`.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _showGlobalError = false;
  bool _isSubmitting = false;
  String _globalMessage = 'Check your credentials and try again';
  String? _identifierError;
  String? _passwordError;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidIdentifier(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return false;
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (emailRegex.hasMatch(value)) return true;
    final digitsOnly = value.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    return RegExp(r'^\d{9,15}$').hasMatch(digitsOnly);
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    final identifier = _identifierController.text;
    final password = _passwordController.text;

    final validIdentifier = _isValidIdentifier(identifier);
    final validPassword = password.length >= 6;

    setState(() {
      _identifierError = validIdentifier
          ? null
          : 'Please enter a valid email or phone number.';
      _passwordError =
          validPassword ? null : 'Incorrect email/phone number or password.';
      _showGlobalError = !validIdentifier || !validPassword;
      _globalMessage = 'Check your credentials and try again';
    });
    if (!validIdentifier || !validPassword) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      final session = await ref.read(authRepositoryProvider).login(
            identifier: Validators.normalizeIdentifier(identifier),
            password: password,
          );
      ref.read(sessionProvider.notifier).setSession(session);
      if (!mounted) return;
      final isAdmin = session.user.role.trim().toUpperCase() == 'ADMIN';
      context.go(isAdmin ? '/admin/home' : '/home');
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.type == AuthFailureType.accountNotFound) {
        context.push('/account-not-found');
        return;
      }
      setState(() {
        _showGlobalError = true;
        if (e.type == AuthFailureType.network ||
            e.type == AuthFailureType.unknown) {
          _globalMessage = e.message;
        } else {
          _passwordError = 'Incorrect email/phone number or password.';
        }
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildForgotPasswordAction() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/forgot-password'),
        child: Text(
          'Forgot password?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            height: 20 / 15,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ─── Brand Logo & Welcome Header ───
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 24),
                    child: Column(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.pureBlack.withValues(alpha: 0.08),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              'assets/images/salon_wow_logo.png',
                              width: 96,
                              height: 96,
                              fit: BoxFit.cover,
                              semanticLabel: 'Salon WOW Logo',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Welcome back',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.6,
                            height: 32 / 24,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Log in to your account',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.neutralSubtext,
                            height: 20 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ─── Screen 05 Global Error Banner ───
                  if (_showGlobalError) ...[
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.errorMaterial.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: AppColors.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _globalMessage,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onErrorContainer,
                                height: 16 / 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ] else
                    const SizedBox(height: 8),

                  // ─── Email or Phone Number Field ───
                  Text(
                    'Email or phone number',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      height: 18 / 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _LoginInputBox(
                    controller: _identifierController,
                    hintText: 'e.g. +94 77 123 4567 or name@example.com',
                    hasError: _identifierError != null,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_identifierError != null) {
                        setState(() => _identifierError = null);
                      }
                    },
                    suffixIcon: _identifierError != null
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
                  if (_identifierError != null) ...[
                    const SizedBox(height: 6),
                    _FieldErrorRow(message: _identifierError!),
                  ],
                  const SizedBox(height: 16),

                  // ─── Password Field ───
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        'Password',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 18 / 14,
                        ),
                      ),
                      if (_passwordError != null) _buildForgotPasswordAction(),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _LoginInputBox(
                    controller: _passwordController,
                    hintText: 'Enter your password',
                    hasError: _passwordError != null,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _handleSubmit(),
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() => _passwordError = null);
                      }
                    },
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      tooltip:
                          _obscurePassword ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: AppColors.neutralSubtext,
                      ),
                      splashRadius: 20,
                    ),
                  ),
                  if (_passwordError != null) ...[
                    const SizedBox(height: 6),
                    _FieldErrorRow(message: _passwordError!),
                  ] else ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _buildForgotPasswordAction(),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // ─── Log in Submit Button ───
                  Material(
                    color: AppColors.pureBlack,
                    borderRadius: BorderRadius.circular(8),
                    elevation: 1,
                    shadowColor: AppColors.pureBlack.withValues(alpha: 0.05),
                    child: InkWell(
                      onTap: _isSubmitting ? null : _handleSubmit,
                      mouseCursor: _isSubmitting
                          ? SystemMouseCursors.basic
                          : SystemMouseCursors.click,
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        height: 50,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Log in',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                height: 18 / 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (_isSubmitting)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            else
                              const ArrowRightIcon(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ─── Footer Link ───
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push('/register'),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Don\'t have an account?  ',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.neutralSubtext,
                              height: 20 / 14,
                            ),
                          ),
                          Text(
                            'Create account',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              height: 18 / 14,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.textPrimary,
                              decorationThickness: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginInputBox extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool hasError;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffixIcon;

  const _LoginInputBox({
    required this.controller,
    required this.hintText,
    required this.hasError,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasError ? AppColors.errorMaterial : AppColors.divider,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textPrimary,
          letterSpacing: obscureText ? 1.4 : 0,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.dotGray,
            letterSpacing: 0,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}

class _FieldErrorRow extends StatelessWidget {
  final String message;

  const _FieldErrorRow({required this.message});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.close_rounded,
          size: 12,
          color: AppColors.errorMaterial,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            message,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.errorMaterial,
              letterSpacing: 0.44,
              height: 14 / 11,
            ),
          ),
        ),
      ],
    );
  }
}
