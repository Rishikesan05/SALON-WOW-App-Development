import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Multi-step progress header shown at the top of the booking flow screens.
class BookingStepHeader extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final String stepTitle;
  final String? stepSubtitle;

  const BookingStepHeader({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
    required this.stepTitle,
    this.stepSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final safeTotal = totalSteps > 0 ? totalSteps : 1;
    final clampedStep = currentStep.clamp(1, safeTotal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'STEP $clampedStep OF $safeTotal',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
                color: AppColors.goldMuted,
              ),
            ),
            const Spacer(),
            Text(
              '${((clampedStep / safeTotal) * 100).round()}%',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.neutralSubtext,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(safeTotal, (index) {
            final isFilled = index < clampedStep;
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: index == safeTotal - 1 ? 0 : 6),
                decoration: BoxDecoration(
                  color: isFilled ? AppColors.pureBlack : AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        Text(
          stepTitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        if (stepSubtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            stepSubtitle!,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.neutralSubtext,
            ),
          ),
        ],
      ],
    );
  }
}
