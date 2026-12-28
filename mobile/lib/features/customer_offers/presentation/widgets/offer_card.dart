import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../services/presentation/widgets/service_card.dart'
    show formatLkrPrice;
import '../../data/customer_offer_models.dart';

/// Figma `25 Offers.png` exact compact horizontal offer card:
/// Left 96x96 rounded photo with amber badge -> Right title, 1-line subtitle,
/// "Valid till ..." row, price + struck-through original price + black Claim pill.
class OfferCard extends StatelessWidget {
  final CustomerOffer offer;
  final VoidCallback onTap;
  final VoidCallback? onClaim;

  const OfferCard({
    super.key,
    required this.offer,
    required this.onTap,
    this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final original = offer.originalPrice;
    final savings = offer.savingsAmount;
    final validLabel = formatOfferValidUntil(offer.validUntil);

    final String badgeText;
    if (offer.discountPercent > 0) {
      badgeText = '${offer.discountPercent.toStringAsFixed(0)}% OFF';
    } else if (offer.wowPoints > 0) {
      badgeText = '${offer.wowPoints} WOW';
    } else {
      badgeText = offer.category.label;
    }

    return Container(
      key: Key('customer_offer_${offer.id}'),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left square photo with amber pill overlay (Figma Exact)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 96,
                    height: 108,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          AppImages.forOffer(offer.title),
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          left: 6,
                          top: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9DFB0)
                                  .withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              badgeText,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Right details column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (offer.description.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          offer.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: AppColors.neutralSubtext,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: AppColors.goldMuted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              validLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.neutralSubtext,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      offer.cashPrice <= 0
                                          ? 'FREE'
                                          : formatLkrPrice(
                                              offer.cashPrice.toDouble(),
                                            ),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: offer.cashPrice <= 0
                                            ? AppColors.goldMuted
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                    if (savings > 0)
                                      Text(
                                        formatLkrPrice(original),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          color: AppColors.textLight,
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                      ),
                                  ],
                                ),
                                if (savings > 0)
                                  Text(
                                    'Save ${formatLkrPrice(savings)}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.success,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            key: Key('customer_offer_claim_${offer.id}'),
                            onPressed: onClaim ?? onTap,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              'Claim',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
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
          ),
        ),
      ),
    );
  }
}
