import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/constants/app_colors.dart';
import 'package:salon_wow/core/constants/app_text_styles.dart';

void main() {
  group('AppColors', () {
    test('brand colors match design tokens', () {
      expect(AppColors.primary, const Color(0xFF111111));
      expect(AppColors.secondary, const Color(0xFFF4F4F2));
      expect(AppColors.canvas, const Color(0xFFFBF9F5));
      expect(AppColors.accent, const Color(0xFFDE9D2E));
      expect(AppColors.goldMuted, const Color(0xFF8B6F47));
    });

    test('semantic colors are defined', () {
      expect(AppColors.error, isNotNull);
      expect(AppColors.success, isNotNull);
      expect(AppColors.warning, isNotNull);
      expect(AppColors.info, isNotNull);
      expect(AppColors.errorContainer, isNotNull);
      expect(AppColors.onErrorContainer, isNotNull);
    });

    test('text and surface colors are defined', () {
      expect(AppColors.textPrimary, isNotNull);
      expect(AppColors.neutralSubtext, isNotNull);
      expect(AppColors.cardBackground, isNotNull);
      expect(AppColors.divider, isNotNull);
      expect(AppColors.shimmerBase, isNotNull);
      expect(AppColors.shimmerHighlight, isNotNull);
    });
  });

  group('AppTextStyles', () {
    test('headings use expected sizes and weights', () {
      expect(AppTextStyles.heading1.fontSize, 28);
      expect(AppTextStyles.heading1.fontWeight, FontWeight.bold);
      expect(AppTextStyles.heading2.fontSize, 22);
      expect(AppTextStyles.heading3.fontSize, 18);
    });

    test('body and label styles are defined', () {
      expect(AppTextStyles.bodyLarge.fontSize, 16);
      expect(AppTextStyles.bodyMedium.fontSize, 14);
      expect(AppTextStyles.label.fontSize, 14);
      expect(AppTextStyles.caption.fontSize, 12);
      expect(AppTextStyles.button.fontWeight, FontWeight.w600);
    });
  });
}