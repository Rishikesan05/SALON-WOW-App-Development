import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import 'profile_header_card.dart';

/// Centered avatar picker with floating black edit icon badge on Screen 29.
class EditProfileAvatarPicker extends StatelessWidget {
  final String avatarUrl;
  final String initials;
  final VoidCallback onPickPhoto;

  const EditProfileAvatarPicker({
    super.key,
    required this.avatarUrl,
    required this.initials,
    required this.onPickPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE5E2DB), width: 2),
            ),
            child: ProfileAvatarCircle(
              avatarUrl: avatarUrl,
              initials: initials,
              radius: 40,
            ),
          ),
          Positioned(
            right: -2,
            bottom: 0,
            child: GestureDetector(
              onTap: onPickPhoto,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.pureBlack,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.canvas, width: 2),
                ),
                child: const Icon(
                  Icons.edit_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-option segmented gender pill toggle on Screen 29.
class GenderSegmentedToggle extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const GenderSegmentedToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFECEAE4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _GenderOption(
              label: 'Male',
              icon: Icons.male_rounded,
              active: selected == 'Male',
              onTap: () => onChanged('Male'),
            ),
          ),
          Expanded(
            child: _GenderOption(
              label: 'Female',
              icon: Icons.female_rounded,
              active: selected == 'Female',
              onTap: () => onChanged('Female'),
            ),
          ),
        ],
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _GenderOption({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? AppColors.textPrimary : const Color(0xFF8C877E),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? AppColors.textPrimary : const Color(0xFF8C877E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Styled rounded white text input matching the Edit Profile mockup (Screen 29).
class ProfileLabeledTextField extends StatelessWidget {
  final Key? fieldKey;
  final TextEditingController controller;
  final IconData leadingIcon;
  final Widget? trailing;
  final String hintText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const ProfileLabeledTextField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.leadingIcon,
    this.trailing,
    required this.hintText,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: AppColors.textLight,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        prefixIcon: Icon(leadingIcon, size: 19, color: const Color(0xFF8C877E)),
        suffixIcon: trailing,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFECEAE4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.4),
        ),
      ),
    );
  }
}

/// Sri Lanka phone input with flag pill and verified amber shield badge.
class ProfilePhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const ProfilePhoneField({
    super.key,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const Key('edit_profile_phone'),
      controller: controller,
      keyboardType: TextInputType.phone,
      validator: validator,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: '+94 77 123 4567',
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🇱🇰', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Container(
                width: 1,
                height: 20,
                color: const Color(0xFFE5E2DB),
              ),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: const Icon(
          Icons.verified_user_outlined,
          size: 18,
          color: AppColors.accent,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFECEAE4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.4),
        ),
      ),
    );
  }
}
