import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/constants/app_colors.dart';
import 'package:salon_wow/core/constants/app_text_styles.dart';

void main() {
  group('QA — AppTextStyles typographic scale invariants', () {
    test('heading sizes decrease strictly from heading1 to heading3', () {
      expect(AppTextStyles.heading1.fontSize!, greaterThan(AppTextStyles.heading2.fontSize!));
      expect(AppTextStyles.heading2.fontSize!, greaterThan(AppTextStyles.heading3.fontSize!));
      expect(AppTextStyles.heading3.fontSize!, greaterThan(AppTextStyles.bodyLarge.fontSize!));
    });

    test('body and caption sizes maintain readable floor (>=12px)', () {
      expect(AppTextStyles.bodyLarge.fontSize!, greaterThanOrEqualTo(16));
      expect(AppTextStyles.bodyMedium.fontSize!, greaterThanOrEqualTo(14));
      expect(AppTextStyles.label.fontSize!, greaterThanOrEqualTo(14));
      expect(AppTextStyles.button.fontSize!, greaterThanOrEqualTo(14));
      expect(AppTextStyles.caption.fontSize!, greaterThanOrEqualTo(12));
    });

    test('body line-heights stay within comfortable reading range (1.2–1.8)', () {
      expect(AppTextStyles.bodyLarge.height, inInclusiveRange(1.2, 1.8));
      expect(AppTextStyles.bodyMedium.height, inInclusiveRange(1.2, 1.8));
    });

    test('heading weights are semi-bold or bolder and use primary text color', () {
      expect(AppTextStyles.heading1.fontWeight!.value, greaterThanOrEqualTo(FontWeight.w600.value));
      expect(AppTextStyles.heading2.fontWeight!.value, greaterThanOrEqualTo(FontWeight.w600.value));
      expect(AppTextStyles.heading3.fontWeight!.value, greaterThanOrEqualTo(FontWeight.w600.value));
      expect(AppTextStyles.heading1.color, AppColors.textPrimary);
      expect(AppTextStyles.heading2.color, AppColors.textPrimary);
      expect(AppTextStyles.heading3.color, AppColors.textPrimary);
    });

    test('button style remains color-agnostic so buttons control foreground color', () {
      expect(AppTextStyles.button.color, isNull);
      expect(AppTextStyles.button.letterSpacing, greaterThan(0));
    });
  });
}
