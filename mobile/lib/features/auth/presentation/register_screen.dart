import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../data/auth_models.dart';
import 'widgets/auth_widgets.dart';

/// Screen 07 - Create account form. Validates locally, then hands the draft to
/// the phone verification screen; the account is created after verification.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController();
  final _passwordController = TextEditingController();

  Gender _gender = Gender.female;
  bool _obscurePassword = true;
  final Map<String, String> _errors = {};

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearError(String key) {
    if (_errors.containsKey(key)) setState(() => _errors.remove(key));
  }

  void _submit() {
    final errors = <String, String>{};
    final name = _nameController.text.trim();
    final phone = Validators.normalizeLkPhone(_phoneController.text);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty) errors['name'] = 'Please enter your full name.';
    if (phone == null) {
      errors['phone'] = 'Enter a valid Sri Lankan mobile number (9 digits).';
    }
    if (!Validators.isGmail(email)) {
      errors['email'] = 'Only @gmail.com addresses are allowed.';
    }
    if (!Validators.hasMinLength(password)) {
      errors['password'] = 'Password must be at least 8 characters.';
    }

    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
    });
    if (errors.isNotEmpty) return;

    FocusScope.of(context).unfocus();
    context.push(
      '/verify-phone',
      extra: RegisterDraft(
        fullName: name,
        phone: phone!,
        email: email.toLowerCase(),
        gender: _gender,
        city: _cityController.text,
        password: password,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AuthLogo(size: 64)),
          const SizedBox(height: 24),
          const AuthHeading(
            title: 'Create account',
            subtitle: 'Create an account to book your appointments',
            titleSize: 26,
          ),
          const SizedBox(height: 28),
          AuthTextField(
            label: 'Full name',
            controller: _nameController,
            hintText: 'Kasun Perera',
            prefixIcon: Icons.person_outline_rounded,
            hasError: _errors.containsKey('name'),
            textInputAction: TextInputAction.next,
            onChanged: (_) => _clearError('name'),
          ),
          _fieldError('name'),
          const SizedBox(height: 18),
          AuthTextField(
            label: 'Phone number',
            controller: _phoneController,
            hintText: '77 123 4567',
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            hasError: _errors.containsKey('phone'),
            onChanged: (_) => _clearError('phone'),
            prefix: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.phone_outlined,
                    size: 20,
                    color: AppColors.neutralSubtext,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+94',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const SizedBox(
                    width: 1,
                    height: 20,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: AppColors.divider),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _fieldError('phone'),
          const SizedBox(height: 18),
          AuthTextField(
            label: 'Email address',
            controller: _emailController,
            hintText: 'kasun@gmail.com',
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            hasError: _errors.containsKey('email'),
            onChanged: (_) => _clearError('email'),
          ),
          _fieldError('email'),
          const SizedBox(height: 18),
          Text(
            'Gender',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          _GenderToggle(
            value: _gender,
            onChanged: (g) => setState(() => _gender = g),
          ),
          const SizedBox(height: 18),
          AuthTextField(
            label: 'Your City / Location',
            controller: _cityController,
            hintText: 'e.g. Balangoda, Ratnapura',
            prefixIcon: Icons.location_on_outlined,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 18),
          AuthTextField(
            label: 'Password',
            controller: _passwordController,
            hintText: 'Create secure password',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            hasError: _errors.containsKey('password'),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            onChanged: (_) => _clearError('password'),
            suffix: PasswordVisibilityToggle(
              obscured: _obscurePassword,
              onToggle: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          _fieldError('password'),
          const SizedBox(height: 28),
          AuthPrimaryButton(label: 'Create account', onPressed: _submit),
          const SizedBox(height: 20),
          AuthFooterLink(
            prompt: 'Already have an account?',
            action: 'Log in',
            onTap: () => context.go('/login'),
          ),
        ],
      ),
    );
  }

  Widget _fieldError(String key) {
    final msg = _errors[key];
    if (msg == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: AuthErrorText(message: msg),
    );
  }
}

class _GenderToggle extends StatelessWidget {
  final Gender value;
  final ValueChanged<Gender> onChanged;

  const _GenderToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: Gender.values.map((g) {
          final selected = g == value;
          return Expanded(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => onChanged(g),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    g.label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.neutralSubtext,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
