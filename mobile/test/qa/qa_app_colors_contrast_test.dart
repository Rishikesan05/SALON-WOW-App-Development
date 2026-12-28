import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/constants/app_colors.dart';

double _relativeLuminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrastRatio(Color a, Color b) {
  final la = _relativeLuminance(a);
  final lb = _relativeLuminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('QA — AppColors accessibility & design invariants', () {
    test('all palette tokens are fully opaque (alpha == 1.0)', () {
      const tokens = [
        AppColors.primary,
        AppColors.pureBlack,
        AppColors.secondary,
        AppColors.canvas,
        AppColors.accent,
        AppColors.goldMuted,
        AppColors.error,
        AppColors.errorMaterial,
        AppColors.errorContainer,
        AppColors.onErrorContainer,
        AppColors.success,
        AppColors.warning,
        AppColors.info,
        AppColors.textPrimary,
        AppColors.textSecondary,
        AppColors.neutralSubtext,
        AppColors.textLight,
        AppColors.dotGray,
        AppColors.cardBackground,
        AppColors.divider,
        AppColors.shimmerBase,
        AppColors.shimmerHighlight,
      ];
      for (final color in tokens) {
        expect(color.a, closeTo(1.0, 0.001));
      }
    });

    test('primary text meets WCAG AA (>=4.5:1) on canvas, card, and secondary surfaces', () {
      expect(_contrastRatio(AppColors.textPrimary, AppColors.canvas), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.textPrimary, AppColors.cardBackground), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.textPrimary, AppColors.secondary), greaterThanOrEqualTo(4.5));
    });

    test('secondary and neutral subtext meet WCAG AA (>=4.5:1) on ivory canvas and white', () {
      expect(_contrastRatio(AppColors.neutralSubtext, AppColors.canvas), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.neutralSubtext, AppColors.cardBackground), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(AppColors.textSecondary, AppColors.cardBackground), greaterThanOrEqualTo(4.5));
    });

    test('error banner foreground meets WCAG AA on errorContainer', () {
      expect(
        _contrastRatio(AppColors.onErrorContainer, AppColors.errorContainer),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('white text on pureBlack and primary CTAs has strong contrast (>15:1)', () {
      expect(_contrastRatio(Colors.white, AppColors.pureBlack), greaterThan(15.0));
      expect(_contrastRatio(Colors.white, AppColors.primary), greaterThan(15.0));
    });
  });
}
