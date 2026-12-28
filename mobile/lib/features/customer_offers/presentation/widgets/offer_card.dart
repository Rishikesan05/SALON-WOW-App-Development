import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../services/presentation/widgets/service_card.dart'
    show formatLkrPrice;
import '../../data/customer_offer_models.dart';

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
    final category = offer.category;
    final original = offer.originalPrice;
    final savings = offer.savingsAmount;
    final validLabel = formatOfferValidUntil(offer.validUntil);
    final daysLeft = offerDaysRemaining(offer.validUntil);

    return Container(
      key: Key('customer_offer_${offer.id}'),
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 126,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      AppImages.forOffer(offer.title),
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.2),
                            Colors.black.withValues(alpha: 0.5),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 10,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              offer.discountPercent > 0
                                  ? '${offer.discountPercent.toStringAsFixed(0)}% OFF'
                                  : (offer.wowPoints > 0
                                      ? '${offer.wowPoints} WOW PTS'
                                      : 'EXCLUSIVE'),
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              category.label,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                  offer.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (offer.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    offer.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 13,
                      color: AppColors.neutralSubtext,
                      height: 1.35,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (offer.stylist != null &&
                        offer.stylist!.name.trim().isNotEmpty)
                      _Meta(
                        icon: Icons.person_outline_rounded,
                        label: offer.stylist!.name,
                      ),
                    if (offer.serviceName.isNotEmpty)
                      _Meta(
                        icon: Icons.content_cut_rounded,
                        label: offer.serviceName,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (savings > 0) ...[
                            Text(
                              formatLkrPrice(original),
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 12,
                                color: AppColors.neutralSubtext,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(height: 2),
                          ],
                          Text(
                            formatLkrPrice(offer.cashPrice.toDouble()),
                            style: AppTextStyles.label.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (savings > 0)
                            Text(
                              'Save ${formatLkrPrice(savings)}',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 12,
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
                        foregroundColor: AppColors.cardBackground,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Claim'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: AppColors.neutralSubtext,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        daysLeft != null && daysLeft <= 3 && daysLeft > 0
                            ? '$validLabel · $daysLeft days left'
                            : validLabel,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11,
                          color: AppColors.neutralSubtext,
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
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Meta({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.neutralSubtext),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12,
            color: AppColors.neutralSubtext,
          ),
        ),
      ],
    );
  }
}