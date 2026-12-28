import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import 'profile_shared_widgets.dart';

/// Version and last-updated meta row shown at the top of Privacy Policy (Screen 32).
class PrivacyMetaHeader extends StatelessWidget {
  final String lastUpdated;
  final String version;

  const PrivacyMetaHeader({
    super.key,
    this.lastUpdated = 'Last updated: October 2026',
    this.version = 'v2.4',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(
              Icons.verified_user_outlined,
              size: 14,
              color: Color(0xFF8C877E),
            ),
            const SizedBox(width: 6),
            Text(
              lastUpdated,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF8C877E),
              ),
            ),
          ],
        ),
        ProfilePillBadge(
          label: version,
          backgroundColor: const Color(0xFFECEAE4),
          textColor: AppColors.textPrimary,
        ),
      ],
    );
  }
}

/// Highlight card with tinted icon box for Privacy Policy topics (Screen 32).
class PrivacyHighlightCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String body;

  const PrivacyHighlightCard({
    super.key,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    height: 1.45,
                    color: const Color(0xFF6B665D),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
