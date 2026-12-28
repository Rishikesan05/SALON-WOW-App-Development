import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/customer_profile_models.dart';
import 'profile_shared_widgets.dart';

/// Top identity card on Screen 28 displaying avatar, verified badge, phone, and location.
class ProfileHeaderCard extends StatelessWidget {
  final CustomerProfile profile;

  const ProfileHeaderCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final displayName =
        profile.name.trim().isEmpty ? 'Salon WOW Customer' : profile.name.trim();
    return ProfileSurfaceCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        children: [
          ProfileAvatarCircle(
            avatarUrl: profile.avatarUrl,
            initials: profile.initials,
            radius: 26,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.verified_rounded,
                      size: 16,
                      color: AppColors.accent,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  profile.phone.isEmpty ? '+94 77 123 4567' : profile.phone,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.neutralSubtext,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: Color(0xFF9C968C),
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        profile.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: const Color(0xFF9C968C),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular avatar with graceful initials fallback when no image URL is set.
class ProfileAvatarCircle extends StatelessWidget {
  final String avatarUrl;
  final String initials;
  final double radius;

  const ProfileAvatarCircle({
    super.key,
    required this.avatarUrl,
    required this.initials,
    this.radius = 26,
  });

  @override
  Widget build(BuildContext context) {
    final hasUrl = avatarUrl.trim().isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFE7E2D8),
      backgroundImage: hasUrl ? NetworkImage(avatarUrl) : null,
      child: hasUrl
          ? null
          : Text(
              initials,
              style: GoogleFonts.plusJakartaSans(
                fontSize: radius * 0.62,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
    );
  }
}
