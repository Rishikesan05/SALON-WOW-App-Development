import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/auth_models.dart';
import '../../onboarding/presentation/widgets/arrow_right_icon.dart';
import '../../services/presentation/widgets/service_card.dart';
import '../application/booking_providers.dart';
import '../data/booking_models.dart';
import 'widgets/selected_service_header_card.dart';

/// Screen 23: Booking Summary review & confirmation screen matching Figma.
class BookingSummaryScreen extends ConsumerStatefulWidget {
  final BookingDraft draft;

  const BookingSummaryScreen({super.key, required this.draft});

  @override
  ConsumerState<BookingSummaryScreen> createState() =>
      _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends ConsumerState<BookingSummaryScreen> {
  late Gender _customerGender;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _customerGender = widget.draft.customerGender;
  }

  Future<void> _confirmBooking() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final updatedDraft =
          widget.draft.copyWith(customerGender: _customerGender);
      final appointment = await ref
          .read(bookingRepositoryProvider)
          .createAppointment(updatedDraft);
      ref.read(selectedBookingServiceProvider.notifier).clear();
      ref.invalidate(myAppointmentsProvider);
      if (!mounted) return;
      context.go('/booking/confirmed', extra: appointment);
    } on BookingException catch (err) {
      if (!mounted) return;
      setState(() => _errorMessage = err.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage =
            'Unable to confirm booking right now. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showGenderEditSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Booking Preferences',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Select stylist floor preference for this appointment.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.neutralSubtext,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: Gender.values.map((g) {
                  final selected = g == _customerGender;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: g == Gender.female ? 8 : 0,
                      ),
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => _customerGender = g);
                          Navigator.of(sheetContext).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor:
                              selected ? AppColors.pureBlack : Colors.white,
                          foregroundColor:
                              selected ? Colors.white : AppColors.textPrimary,
                          side: BorderSide(
                            color: selected
                                ? AppColors.pureBlack
                                : AppColors.divider,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text('${g.label} Floor'),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider)?.user;
    final customerName = (user?.fullName ?? '').trim().isNotEmpty
        ? user!.fullName
        : 'Kasun Perera';
    final customerPhone = (user?.phone ?? '').trim().isNotEmpty
        ? Validators.formatLkPhone(user!.phone)
        : '+94 77 123 4567';
    final service = widget.draft.service;
    final points = service.pointsReward > 0 ? service.pointsReward : 25;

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
          'Booking Summary',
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ─── 1. Selected Service Card ───
                  SelectedServiceHeaderCard(service: service),
                  const SizedBox(height: 14),

                  // ─── 2. Appointment Details Card ───
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'APPOINTMENT',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.7,
                                color: AppColors.neutralSubtext,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              key: const Key('summary_change_slot_btn'),
                              onTap: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go(
                                    '/booking/select-slot',
                                    extra: service,
                                  );
                                }
                              },
                              child: Text(
                                'Change',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _SummaryDetailRow(
                          icon: Icons.calendar_today_outlined,
                          primaryText:
                              '${formatFullAppointmentDate(widget.draft.selectedDate)} • ${widget.draft.selectedSlot.label}',
                        ),
                        const SizedBox(height: 10),
                        _SummaryDetailRow(
                          icon: Icons.person_outline_rounded,
                          primaryText: widget.draft.stylistName,
                          secondaryText: '(${widget.draft.stylistTitle})',
                        ),
                        const SizedBox(height: 10),
                        const _SummaryDetailRow(
                          icon: Icons.storefront_outlined,
                          primaryText: 'Salon WOW',
                          secondaryText: '• Belihuloya',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ─── 3. Customer Contact Card ───
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    decoration: _cardDecoration(),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.secondary,
                          child: Text(
                            customerName.characters.first.toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                customerName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                customerPhone,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.neutralSubtext,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: _showGenderEditSheet,
                          child: Text(
                            'Edit',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ─── 4. WOW Points & AI Credits Reward Banner ───
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6EFE2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Earn +$points WOW Points & +2 AI Credits',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ─── 5. Payment Breakdown Card ───
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PAYMENT',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: AppColors.neutralSubtext,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              'Service Total',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppColors.neutralSubtext,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              formatLkrPrice(service.price),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              'Taxes & Fees',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppColors.neutralSubtext,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Included',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.goldMuted,
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: AppColors.divider),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Payable',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Pay at salon',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: AppColors.neutralSubtext,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatLkrPrice(service.price),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 16,
                            color: AppColors.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // ─── 6. Confirm Booking Primary CTA ───
                  Material(
                    color: AppColors.pureBlack,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      key: const Key('confirm_booking_btn'),
                      onTap: _submitting ? null : _confirmBooking,
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        height: 52,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Confirm Booking',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (_submitting)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            else
                              const ArrowRightIcon(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ─── Cancellation Policy Note ───
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 13,
                        color: AppColors.goldMuted,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Free cancellation up to 2 hours before appointment',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppColors.neutralSubtext,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.05),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}

class _SummaryDetailRow extends StatelessWidget {
  final IconData icon;
  final String primaryText;
  final String? secondaryText;

  const _SummaryDetailRow({
    required this.icon,
    required this.primaryText,
    this.secondaryText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.neutralSubtext),
        const SizedBox(width: 10),
        Expanded(
          child: Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                primaryText,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (secondaryText != null)
                Text(
                  secondaryText!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.neutralSubtext,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
