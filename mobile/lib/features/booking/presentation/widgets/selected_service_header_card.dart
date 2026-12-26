import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../services/data/service_models.dart';
import '../../../services/presentation/widgets/service_card.dart';

/// Compact summary card showing selected service thumbnail, duration, and LKR price
/// shared across Figma Screen 22 (`Select Date & Time`) and Screen 23 (`Booking Summary`).
class SelectedServiceHeaderCard extends StatelessWidget {
  final SalonService service;

  const SelectedServiceHeaderCard({super.key, required this.service});

  IconData _iconForCategory(ServiceCategory category) {
    switch (category) {
      case ServiceCategory.men:
        return Icons.face_6_rounded;
      case ServiceCategory.women:
        return Icons.auto_awesome_rounded;
      case ServiceCategory.kids:
        return Icons.child_care_rounded;
      case ServiceCategory.unisex:
        return Icons.content_cut_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.secondary,
                  AppColors.goldMuted.withValues(alpha: 0.28),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconForCategory(service.category),
              size: 24,
              color: AppColors.goldMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: AppColors.neutralSubtext,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${service.durationMinutes} mins',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatLkrPrice(service.price),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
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
