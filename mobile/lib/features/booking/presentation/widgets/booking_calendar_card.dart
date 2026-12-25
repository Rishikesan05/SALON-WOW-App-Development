import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/booking_models.dart';

/// Interactive monthly calendar card matching Figma Screen 22 (`Select Date & Time`).
class BookingCalendarCard extends StatelessWidget {
  final DateTime displayedMonth;
  final DateTime selectedDate;
  final DateTime minSelectableDate;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const BookingCalendarCard({
    super.key,
    required this.displayedMonth,
    required this.selectedDate,
    required this.minSelectableDate,
    required this.onDateSelected,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  static const List<String> _weekdayLabels = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(displayedMonth.year, displayedMonth.month, 1);
    final daysInMonth =
        DateTime(displayedMonth.year, displayedMonth.month + 1, 0).day;
    final leadingDays = firstOfMonth.weekday - 1; // Monday = 0 .. Sunday = 6
    final prevMonthLastDay =
        DateTime(displayedMonth.year, displayedMonth.month, 0).day;

    final totalCells = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;
    final minDay = DateTime(
      minSelectableDate.year,
      minSelectableDate.month,
      minSelectableDate.day,
    );
    final canGoPrev = DateTime(displayedMonth.year, displayedMonth.month, 1)
        .isAfter(DateTime(minDay.year, minDay.month, 1));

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ─── Month Header & Prev/Next Arrows ───
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatMonthYearHeader(displayedMonth),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tap a date to view slots',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                  ],
                ),
              ),
              _MonthChevronButton(
                key: const Key('calendar_prev_month'),
                icon: Icons.chevron_left_rounded,
                enabled: canGoPrev,
                onTap: onPreviousMonth,
              ),
              const SizedBox(width: 8),
              _MonthChevronButton(
                key: const Key('calendar_next_month'),
                icon: Icons.chevron_right_rounded,
                enabled: true,
                onTap: onNextMonth,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ─── M T W T F S S Weekday Header ───
          Row(
            children: List.generate(7, (index) {
              final isSunday = index == 6;
              return Expanded(
                child: Center(
                  child: Text(
                    _weekdayLabels[index],
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color:
                          isSunday ? AppColors.accent : AppColors.neutralSubtext,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),

          // ─── Day Cells Grid ───
          ...List.generate(totalCells ~/ 7, (week) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: List.generate(7, (weekdayIdx) {
                  final cellIndex = week * 7 + weekdayIdx;
                  final dayOffset = cellIndex - leadingDays + 1;

                  if (dayOffset < 1) {
                    final dayNum = prevMonthLastDay + dayOffset;
                    return Expanded(
                      child: _DayCell(
                        label: '$dayNum',
                        isOutsideMonth: true,
                        isSelected: false,
                        isDisabled: true,
                      ),
                    );
                  }
                  if (dayOffset > daysInMonth) {
                    final dayNum = dayOffset - daysInMonth;
                    return Expanded(
                      child: _DayCell(
                        label: '$dayNum',
                        isOutsideMonth: true,
                        isSelected: false,
                        isDisabled: true,
                      ),
                    );
                  }

                  final cellDate = DateTime(
                    displayedMonth.year,
                    displayedMonth.month,
                    dayOffset,
                  );
                  final isBeforeMin = cellDate.isBefore(minDay);
                  final isSelected = _isSameDay(cellDate, selectedDate);

                  return Expanded(
                    child: _DayCell(
                      key: Key('calendar_day_${formatBookingDateYmd(cellDate)}'),
                      label: '$dayOffset',
                      isOutsideMonth: false,
                      isSelected: isSelected,
                      isDisabled: isBeforeMin,
                      onTap: isBeforeMin ? null : () => onDateSelected(cellDate),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MonthChevronButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _MonthChevronButton({
    super.key,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.secondary,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: enabled ? onTap : null,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(
            icon,
            size: 18,
            color: enabled ? AppColors.textPrimary : AppColors.dotGray,
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final String label;
  final bool isOutsideMonth;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback? onTap;

  const _DayCell({
    super.key,
    required this.label,
    required this.isOutsideMonth,
    required this.isSelected,
    required this.isDisabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isSelected
        ? Colors.white
        : (isOutsideMonth || isDisabled)
            ? AppColors.dotGray
            : AppColors.textPrimary;

    return Center(
      child: GestureDetector(
        onTap: isDisabled ? null : onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.pureBlack : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
