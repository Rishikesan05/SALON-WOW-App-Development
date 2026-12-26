import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../onboarding/presentation/widgets/arrow_right_icon.dart';
import '../../services/data/service_models.dart';
import '../../services/presentation/widgets/service_card.dart';
import '../application/booking_providers.dart';
import '../data/booking_models.dart';
import 'widgets/available_time_slots_card.dart';
import 'widgets/booking_calendar_card.dart';
import 'widgets/selected_service_header_card.dart';

/// Screen 22: Select Date & Time screen matching Figma booking flow.
class SelectDateTimeScreen extends ConsumerStatefulWidget {
  final SalonService service;
  final DateTime? initialDate;

  const SelectDateTimeScreen({
    super.key,
    required this.service,
    this.initialDate,
  });

  @override
  ConsumerState<SelectDateTimeScreen> createState() =>
      _SelectDateTimeScreenState();
}

class _SelectDateTimeScreenState extends ConsumerState<SelectDateTimeScreen> {
  late final DateTime _today;
  late DateTime _selectedDate;
  late DateTime _displayedMonth;
  String? _selectedSlotIso;

  @override
  void initState() {
    super.initState();
    final nowColombo = toColomboWallTime(DateTime.now().toUtc());
    _today = DateTime(nowColombo.year, nowColombo.month, nowColombo.day);
    final seed = widget.initialDate ?? _today;
    _selectedDate = DateTime(seed.year, seed.month, seed.day);
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
  }

  AvailabilityRequest get _availabilityRequest => AvailabilityRequest(
        stylistId: widget.service.stylistId,
        fallbackGender: inferDefaultBookingGender(widget.service),
        dateYmd: formatBookingDateYmd(_selectedDate),
        durationMinutes: widget.service.durationMinutes > 0
            ? widget.service.durationMinutes
            : 30,
      );

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _displayedMonth = DateTime(date.year, date.month, 1);
      _selectedSlotIso = null;
    });
  }

  void _changeMonth(int deltaMonths) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + deltaMonths,
        1,
      );
    });
  }

  BookingTimeSlot? _resolveActiveSlot(StylistDayAvailability? availability) {
    if (availability == null) return null;
    final availableSlots =
        availability.slots.where((s) => s.isAvailable).toList();
    if (availableSlots.isEmpty) return null;
    if (_selectedSlotIso != null) {
      for (final slot in availableSlots) {
        if (slot.startTimeIso == _selectedSlotIso) return slot;
      }
    }
    return availableSlots.first;
  }

  void _goToSummary(
    StylistDayAvailability availability,
    BookingTimeSlot chosenSlot,
  ) {
    final stylistName = availability.stylistName.trim().isNotEmpty
        ? availability.stylistName.trim()
        : (widget.service.stylist?.name ?? 'Salon WOW Stylist');
    final stylistTitle = (widget.service.stylist?.title ?? '').trim().isNotEmpty
        ? widget.service.stylist!.title.trim()
        : 'Senior Stylist';

    final draft = BookingDraft(
      service: widget.service,
      selectedDate: _selectedDate,
      selectedSlot: chosenSlot,
      stylistName: stylistName,
      stylistTitle: stylistTitle,
      customerGender: inferDefaultBookingGender(widget.service),
    );
    context.push('/booking/summary', extra: draft);
  }

  @override
  Widget build(BuildContext context) {
    final availabilityAsync =
        ref.watch(stylistAvailabilityProvider(_availabilityRequest));
    final availability = availabilityAsync.asData?.value;
    final activeSlot = _resolveActiveSlot(availability);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/services');
            }
          },
          icon: const Icon(
            Icons.chevron_left_rounded,
            size: 26,
            color: AppColors.textPrimary,
          ),
        ),
        title: Text(
          'Select Date & Time',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    children: [
                      SelectedServiceHeaderCard(service: widget.service),
                      const SizedBox(height: 14),
                      BookingCalendarCard(
                        displayedMonth: _displayedMonth,
                        selectedDate: _selectedDate,
                        minSelectableDate: _today,
                        onDateSelected: _onDateSelected,
                        onPreviousMonth: () => _changeMonth(-1),
                        onNextMonth: () => _changeMonth(1),
                      ),
                      const SizedBox(height: 14),
                      AvailableTimeSlotsCard(
                        availabilityAsync: availabilityAsync,
                        activeSlot: activeSlot,
                        onSelectSlot: (slot) {
                          setState(() => _selectedSlotIso = slot.startTimeIso);
                        },
                        onRetry: () => ref.invalidate(
                          stylistAvailabilityProvider(_availabilityRequest),
                        ),
                      ),
                    ],
                  ),
                ),

                // ─── Sticky Bottom Summary & CTA Bar ───
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    border: const Border(
                      top: BorderSide(color: AppColors.divider),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                            child: SizedBox(width: 6, height: 6),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              activeSlot != null
                                  ? '${widget.service.durationMinutes} mins • ${formatShortDayMonth(_selectedDate)} • ${activeSlot.label}'
                                  : '${widget.service.durationMinutes} mins • ${formatShortDayMonth(_selectedDate)} • Select a slot',
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.neutralSubtext,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Total ${formatLkrPrice(widget.service.price)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: activeSlot != null
                            ? AppColors.pureBlack
                            : AppColors.dotGray,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          key: const Key('review_booking_summary_btn'),
                          onTap: (availability != null && activeSlot != null)
                              ? () => _goToSummary(availability, activeSlot)
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Review Booking Summary',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const ArrowRightIcon(),
                              ],
                            ),
                          ),
                        ),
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
