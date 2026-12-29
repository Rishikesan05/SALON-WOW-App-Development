import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Rounded portrait card rendering either a base64 AI try-on result or a local asset fallback.
class AiTryOnPreviewCard extends StatelessWidget {
  final String? imageBase64;
  final String? fallbackAsset;
  final String? caption;
  final double height;

  const AiTryOnPreviewCard({
    super.key,
    this.imageBase64,
    this.fallbackAsset,
    this.caption,
    this.height = 310,
  });

  Uint8List? _decodeBytes() {
    final raw = imageBase64?.trim() ?? '';
    if (raw.isEmpty) return null;
    try {
      final cleaned = raw.replaceFirst(RegExp(r'^data:[^;]+;base64,'), '');
      return base64Decode(cleaned);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _decodeBytes();
    Widget imageWidget;
    if (bytes != null && bytes.isNotEmpty) {
      imageWidget = Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: height,
      );
    } else if (fallbackAsset != null && fallbackAsset!.isNotEmpty) {
      imageWidget = Image.asset(
        fallbackAsset!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: height,
      );
    } else {
      imageWidget = Container(
        height: height,
        color: const Color(0xFFEAE6DE),
        alignment: Alignment.center,
        child: const Icon(
          Icons.face_retouching_natural_rounded,
          size: 56,
          color: Color(0xFF9C968C),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFECEAE4)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: imageWidget,
          ),
        ),
        if (caption != null && caption!.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            caption!,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF8C877E),
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact amber pill indicating AI credit consumption on Screens 18–20.
class AiCreditUsageLabel extends StatelessWidget {
  final String text;

  const AiCreditUsageLabel({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.auto_awesome_outlined,
          size: 14,
          color: AppColors.accent,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B665D),
          ),
        ),
      ],
    );
  }
}
