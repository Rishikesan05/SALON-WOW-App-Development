import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import 'profile_shared_widgets.dart';

/// Card listing data that will be permanently removed on account deletion (Screen 31).
class DeleteAccountLossCard extends StatelessWidget {
  const DeleteAccountLossCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'What will be lost:',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ProfilePillBadge(
                label: 'Non-reversible',
                backgroundColor: AppColors.error.withValues(alpha: 0.1),
                textColor: AppColors.error,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _LossItem(
            icon: Icons.emoji_events_outlined,
            label: 'WOW Points balance & active tier',
          ),
          const SizedBox(height: 10),
          const _LossItem(
            icon: Icons.calendar_today_outlined,
            label: 'Appointment bookings & salon history',
          ),
          const SizedBox(height: 10),
          const _LossItem(
            icon: Icons.style_outlined,
            label: 'Saved hair consultations & style records',
          ),
        ],
      ),
    );
  }
}

class _LossItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _LossItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.error),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: const Color(0xFF4A4640),
            ),
          ),
        ),
      ],
    );
  }
}

/// Password confirmation card with amber Secure badge on Screen 31.
class DeletePasswordCard extends StatelessWidget {
  final TextEditingController controller;
  final bool obscureText;
  final VoidCallback onToggleObscure;
  final String? errorText;

  const DeletePasswordCard({
    super.key,
    required this.controller,
    required this.obscureText,
    required this.onToggleObscure,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Enter password to confirm',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 13,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'Secure',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('delete_account_password'),
            controller: controller,
            obscureText: obscureText,
            decoration: InputDecoration(
              hintText: '••••••••',
              filled: true,
              fillColor: const Color(0xFFF6F5F2),
              errorText: errorText,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                  color: const Color(0xFF8C877E),
                ),
                onPressed: onToggleObscure,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE6E3DC)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE6E3DC)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please confirm your current password to proceed with deletion.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: const Color(0xFF8C877E),
            ),
          ),
        ],
      ),
    );
  }
}
