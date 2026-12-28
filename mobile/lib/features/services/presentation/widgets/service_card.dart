import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../data/service_models.dart';

/// Formats a numeric LKR amount as `LKR 2,000` or `LKR 2,000.50`.
String formatLkrPrice(double price) {
  final isWhole = price == price.truncateToDouble();
  final fixed = price.abs().toStringAsFixed(isWhole ? 0 : 2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final buf = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(',');
    buf.write(intPart[i]);
  }
  final sign = price < 0 ? '-' : '';
  final decimals = parts.length > 1 ? '.${parts[1]}' : '';
  return 'LKR $sign$buf$decimals';
}

/// Reusable catalog card displaying a single [SalonService].
class ServiceCard extends StatelessWidget {
  final SalonService service;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;
  final bool isSelected;

  const ServiceCard({
    super.key,
    required this.service,
    this.onTap,
    this.onAdd,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final description = service.description;
    final stylist = service.stylist;

    return Container(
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
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    AppImages.forService(
                      name: service.name,
                      category: service.category.name,
                    ),
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              service.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.label.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              service.category.label,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.goldMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (description != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          description,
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
                          _MetaItem(
                            icon: Icons.timer_outlined,
                            label: '${service.durationMinutes} min',
                          ),
                          if (stylist != null && stylist.name.isNotEmpty)
                            _MetaItem(
                              icon: Icons.person_outline_rounded,
                              label: stylist.name,
                            ),
                          if (service.pointsReward > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 12,
                                    color: AppColors.goldMuted,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '+${service.pointsReward} pts',
                                    style: AppTextStyles.caption.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.goldMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatLkrPrice(service.price),
                              style: AppTextStyles.label.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (onAdd != null)
                            Semantics(
                              button: true,
                              label: 'Add ${service.name}',
                              child: Material(
                                color: isSelected
                                    ? AppColors.goldMuted
                                    : AppColors.pureBlack,
                                borderRadius: BorderRadius.circular(20),
                                child: InkWell(
                                  key: Key('book_service_${service.serviceId}'),
                                  onTap: onAdd,
                                  borderRadius: BorderRadius.circular(20),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isSelected
                                              ? Icons.check_rounded
                                              : Icons.add_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          isSelected ? 'Selected' : 'Book',
                                          style: AppTextStyles.caption.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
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

class _CategoryIconBadge extends StatelessWidget {
  final ServiceCategory category;

  const _CategoryIconBadge({required this.category});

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
      width: 64,
      height: 64,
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
        _iconForCategory(category),
        size: 28,
        color: AppColors.goldMuted,
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.neutralSubtext),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.neutralSubtext,
            ),
          ),
        ),
      ],
    );
  }
}
