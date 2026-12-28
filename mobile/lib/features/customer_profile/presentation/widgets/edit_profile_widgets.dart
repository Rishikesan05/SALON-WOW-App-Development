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
