import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Credit balance card matching Figma Screen 17 ("YOUR BALANCE · 2 Credits").
class AiCreditsBanner extends StatelessWidget {
  final int credits;
  final int maxCredits;

  const AiCreditsBanner({
    super.key,
    required this.credits,
    this.maxCredits = 2,
  });

  @override
  Widget build(BuildContext context) {
    final safeCredits = credits.clamp(0, maxCredits);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEAE4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR BALANCE',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: const Color(0xFF8C877E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$credits ${credits == 1 ? 'Credit' : 'Credits'}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Limit: $maxCredits credits. 1 used per recommendation.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: const Color(0xFF8C877E),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: List.generate(maxCredits, (index) {
              final active = index < safeCredits;
              return Container(
                width: 10,
                height: 24,
                margin: const EdgeInsets.only(left: 5),
                decoration: BoxDecoration(
                  color: active ? AppColors.accent : const Color(0xFFE7E4DC),
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// Three-step "HOW IT WORKS" card matching Figma Screen 17.
class AiHowItWorksCard extends StatelessWidget {
  const AiHowItWorksCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEAE4)),
      ),
      child: const Column(
        children: [
          _HowItWorksStep(
            number: 1,
            title: 'Take or Upload a Photo',
            description:
                'Take a well-lit selfie facing the camera with your facial silhouette clearly visible.',
          ),
          SizedBox(height: 14),
          _HowItWorksStep(
            number: 2,
            title: 'Generate Recommendations',
            description:
                'Use 1 AI credit to receive tailored hairstyles and cut styles for your features.',
          ),
          SizedBox(height: 14),
          _HowItWorksStep(
            number: 3,
            title: 'Unlock More Credits',
            description:
                'Book any salon service at Salon WOW to receive 2 additional AI credits.',
          ),
        ],
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  final int number;
  final String title;
  final String description;

  const _HowItWorksStep({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  height: 1.4,
                  color: const Color(0xFF6B665D),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
