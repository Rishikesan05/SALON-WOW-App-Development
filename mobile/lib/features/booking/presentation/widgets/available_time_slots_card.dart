import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/booking_models.dart';

/// Card rendering `MORNING` and `AFTERNOON` 30-minute interval time-slot chips
/// on Figma Screen 22 (`Select Date & Time`).
class AvailableTimeSlotsCard extends StatelessWidget {
  final AsyncValue<StylistDayAvailability> availabilityAsync;
  final BookingTimeSlot? activeSlot;
  final ValueChanged<BookingTimeSlot> onSelectSlot;
  final VoidCallback onRetry;

  const AvailableTimeSlotsCard({
    super.key,
    required this.availabilityAsync,
    required this.activeSlot,
    required this.onSelectSlot,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Available Time',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '30m interval',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.neutralSubtext,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          availabilityAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            error: (err, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  err is BookingException
                      ? err.message
                      : 'Unable to load time slots.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.errorMaterial,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Retry'),
                ),
              ],
            ),
            data: (availability) {
              final hasAvailable =
                  availability.slots.any((slot) => slot.isAvailable);
              if (availability.slots.isEmpty || !hasAvailable) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No available time slots for this date. Please choose another day.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: AppColors.neutralSubtext,
                    ),
                  ),
                );
              }

              final morning = availability.morningSlots;
              final afternoon = availability.afternoonSlots;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (morning.isNotEmpty) ...[
                    const _SlotPeriodHeader(
                      icon: Icons.wb_twilight_rounded,
                      label: 'MORNING',
                    ),
                    const SizedBox(height: 8),
                    _SlotChipsWrap(
                      slots: morning,
                      activeSlot: activeSlot,
                      onSelectSlot: onSelectSlot,
                    ),
                  ],
                  if (morning.isNotEmpty && afternoon.isNotEmpty)
                    const SizedBox(height: 16),
                  if (afternoon.isNotEmpty) ...[
                    const _SlotPeriodHeader(
                      icon: Icons.wb_sunny_outlined,
                      label: 'AFTERNOON',
                    ),
                    const SizedBox(height: 8),
                    _SlotChipsWrap(
                      slots: afternoon,
                      activeSlot: activeSlot,
                      onSelectSlot: onSelectSlot,
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SlotPeriodHeader extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SlotPeriodHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.neutralSubtext),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: AppColors.neutralSubtext,
          ),
        ),
      ],
    );
  }
}

class _SlotChipsWrap extends StatelessWidget {
  final List<BookingTimeSlot> slots;
  final BookingTimeSlot? activeSlot;
  final ValueChanged<BookingTimeSlot> onSelectSlot;

  const _SlotChipsWrap({
    required this.slots,
    required this.activeSlot,
    required this.onSelectSlot,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: slots.map((slot) {
        final isSelected = activeSlot?.startTimeIso == slot.startTimeIso;
        final isEnabled = slot.isAvailable;

        final bgColor = !isEnabled
            ? AppColors.secondary
            : (isSelected ? AppColors.pureBlack : Colors.white);
        final borderColor = !isEnabled
            ? Colors.transparent
            : (isSelected ? AppColors.pureBlack : AppColors.divider);
        final textColor = !isEnabled
            ? AppColors.dotGray
            : (isSelected ? Colors.white : AppColors.textPrimary);

        return GestureDetector(
          key: Key('slot_${slot.label}'),
          onTap: isEnabled ? () => onSelectSlot(slot) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              slot.label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: textColor,
                decoration:
                    !isEnabled ? TextDecoration.lineThrough : TextDecoration.none,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
