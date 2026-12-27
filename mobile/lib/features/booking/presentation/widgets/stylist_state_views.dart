import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Placeholder shimmer-style skeleton list shown while active stylists load.
class StylistLoadingList extends StatelessWidget {
  final int itemCount;

  const StylistLoadingList({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => const _StylistSkeletonCard(),
    );
  }
}

class _StylistSkeletonCard extends StatelessWidget {
  const _StylistSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.shimmerBase,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBar(width: 140, height: 14),
                const SizedBox(height: 8),
                _SkeletonBar(width: 96, height: 12),
                const SizedBox(height: 10),
                _SkeletonBar(width: double.infinity, height: 10),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _SkeletonBar(width: 68, height: 20, radius: 8),
                    const SizedBox(width: 8),
                    _SkeletonBar(width: 56, height: 20, radius: 8),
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

class _SkeletonBar extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _SkeletonBar({
    required this.width,
    required this.height,
    this.radius = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.shimmerHighlight,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
