import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';

/// Amber progress bar with percentage label matching Figma Screen 19.
class AiProgressBar extends StatelessWidget {
  final double progress;

  const AiProgressBar({
    super.key,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: 7,
            backgroundColor: const Color(0xFFE7E4DC),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$percent%',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF8C877E),
          ),
        ),
      ],
    );
  }
}

/// Step-by-step analysis checklist card matching Figma Screen 19.
class AiAnalyzingChecklistCard extends StatelessWidget {
  final bool faceDetected;
  final bool textureMatched;
  final bool curatingComplete;

  const AiAnalyzingChecklistCard({
    super.key,
    this.faceDetected = true,
    this.textureMatched = true,
    this.curatingComplete = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECEAE4)),
      ),
      child: Column(
        children: [
          _ChecklistItem(
            label: 'Face shape detected',
            completed: faceDetected,
          ),
          const SizedBox(height: 12),
          _ChecklistItem(
            label: 'Hair texture matched',
            completed: textureMatched,
          ),
          const SizedBox(height: 12),
          _ChecklistItem(
            label: curatingComplete
                ? 'Hairstyles curated'
                : 'Curating hairstyles...',
            completed: curatingComplete,
          ),
        ],
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  final String label;
  final bool completed;

  const _ChecklistItem({
    required this.label,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          completed ? Icons.check_circle_rounded : Icons.timelapse_rounded,
          size: 18,
          color: completed ? AppColors.accent : const Color(0xFF9C968C),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: completed ? FontWeight.w600 : FontWeight.w500,
              color: completed
                  ? AppColors.textPrimary
                  : const Color(0xFF6B665D),
            ),
          ),
        ),
      ],
    );
  }
}
