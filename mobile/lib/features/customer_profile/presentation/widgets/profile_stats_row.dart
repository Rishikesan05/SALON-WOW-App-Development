import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/customer_profile_models.dart';
import 'profile_shared_widgets.dart';

/// Two-column KPI row showing WOW Points and AI Credits on Screen 28.
class ProfileStatsRow extends StatelessWidget {
  final CustomerProfile profile;

  const ProfileStatsRow({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'WOW POINTS',
            icon: Icons.emoji_events_outlined,
            value: '${profile.wowPoints}',
            subtitle: profile.tier,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'AI CREDITS',
            icon: Icons.auto_awesome_outlined,
            value: '${profile.aiCredits}',
            unit: 'Credits',
            subtitle: profile.aiCredits > 0 ? 'Active Plan' : 'Top up soon',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final String? unit;
  final String subtitle;

  const _StatCard({
    required this.label,
    required this.icon,
    required this.value,
    this.unit,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSurfaceCard(
      padding: const EdgeInsets.all(14),
      radius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: const Color(0xFF8C877E),
                ),
              ),
              Icon(icon, size: 15, color: AppColors.accent),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accent,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 5),
                Text(
                  unit!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF8C877E),
            ),
          ),
        ],
      ),
    );
  }
}
