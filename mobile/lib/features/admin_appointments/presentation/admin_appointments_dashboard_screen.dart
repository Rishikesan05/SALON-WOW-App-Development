import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/admin_bottom_nav_bar.dart';
import '../application/admin_appointments_providers.dart';
import '../data/admin_appointment_models.dart';
import 'widgets/admin_appointment_card.dart';
import 'widgets/admin_appointment_overlays.dart';
import 'widgets/admin_appointment_widgets.dart';

/// Admin dashboard showing today's operations and appointment lifecycle.
class AdminAppointmentsDashboardScreen extends ConsumerStatefulWidget {
  const AdminAppointmentsDashboardScreen({super.key});

  @override
  ConsumerState<AdminAppointmentsDashboardScreen> createState() =>
      _AdminAppointmentsDashboardScreenState();
}

class _AdminAppointmentsDashboardScreenState
    extends ConsumerState<AdminAppointmentsDashboardScreen> {
  final Set<String> _busyIds = <String>{};
  int _selectedDayOffset = 0;

  static const _shortDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  void _invalidateData() {
    ref.invalidate(adminAppointmentsListProvider);
    ref.invalidate(adminAppointmentsPageProvider);
    ref.invalidate(adminDashboardSummaryProvider);
    ref.invalidate(adminPendingCountProvider);
  }

  void _clearFilters() {
    ref.read(adminAppointmentStatusFilterProvider.notifier).clear();
    ref.read(adminAppointmentGenderFilterProvider.notifier).clear();
  }

  Future<void> _confirm(AdminAppointment appointment) async {
    final id = appointment.appointmentId;
    if (_busyIds.contains(id)) return;
    setState(() => _busyIds.add(id));
    try {
      await ref
          .read(adminAppointmentsRepositoryProvider)
          .confirmAppointment(id);
      _invalidateData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Appointment #$id confirmed.')),
      );
    } on AdminAppointmentsException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to confirm appointment.')),
      );
    } finally {
      if (mounted) setState(() => _busyIds.remove(id));
    }
  }

  Future<void> _reject(AdminAppointment appointment) async {
    final id = appointment.appointmentId;
    if (_busyIds.contains(id)) return;
    final reason = await showRejectAppointmentDialog(
      context,
      appointmentId: id,
    );
    if (reason == null || !mounted) return;

    setState(() => _busyIds.add(id));
    try {
      await ref.read(adminAppointmentsRepositoryProvider).rejectAppointment(
            id,
            reason: reason.isEmpty ? null : reason,
          );
      _invalidateData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Appointment #$id rejected.')),
      );
    } on AdminAppointmentsException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to reject appointment.')),
      );
    } finally {
      if (mounted) setState(() => _busyIds.remove(id));
    }
  }

  Future<void> _complete(AdminAppointment appointment) async {
    final id = appointment.appointmentId;
    if (_busyIds.contains(id)) return;
    final confirmed = await showCompleteAppointmentDialog(
      context,
      appointmentId: id,
    );
    if (!confirmed || !mounted) return;

    setState(() => _busyIds.add(id));
    try {
      await ref
          .read(adminAppointmentsRepositoryProvider)
          .completeAppointment(id);
      _invalidateData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Appointment #$id completed.')),
      );
    } on AdminAppointmentsException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to complete appointment.')),
      );
    } finally {
      if (mounted) setState(() => _busyIds.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusFilter = ref.watch(adminAppointmentStatusFilterProvider);
    final genderFilter = ref.watch(adminAppointmentGenderFilterProvider);
    final summaryAsync = ref.watch(adminDashboardSummaryProvider);
    final listAsync = ref.watch(adminAppointmentsListProvider);
    final hasFilters = statusFilter != null || genderFilter != null;

    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final bookingCount = listAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 1),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Text(
              'Schedule',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${_monthNames[now.month - 1]} ${now.year}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: AppColors.neutralSubtext,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                // Figma `06 Schedule Screen.png` 7-day horizontal week strip
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: Row(
                    children: List.generate(7, (i) {
                      final day = weekStart.add(Duration(days: i));
                      final isToday = day.day == now.day &&
                          day.month == now.month &&
                          day.year == now.year;
                      final selected = _selectedDayOffset == i ||
                          (_selectedDayOffset == 0 && isToday);
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedDayOffset = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _shortDays[day.weekday - 1],
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: selected
                                        ? Colors.white70
                                        : AppColors.neutralSubtext,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${day.day}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.accent
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // Bookings count + "+ Block Slot" pill row (Figma Exact)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                  child: Row(
                    children: [
                      Text(
                        '$bookingCount Bookings',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      OutlinedButton.icon(
                        key: const Key('admin_schedule_block_slot_button'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: Color(0xFFE5E3DD)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () =>
                            context.push('/admin/schedule-blocks'),
                        icon: const Icon(
                          Icons.add_rounded,
                          size: 15,
                          color: AppColors.accent,
                        ),
                        label: Text(
                          'Block Slot',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: summaryAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, _) => Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Unable to load dashboard summary.',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.onErrorContainer,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _invalidateData,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                    data: (summary) =>
                        AdminDashboardSummaryStrip(summary: summary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: AdminAppointmentFilterChips(
                    selectedStatus: statusFilter,
                    onStatusSelected: (value) => ref
                        .read(adminAppointmentStatusFilterProvider.notifier)
                        .select(value),
                    selectedGender: genderFilter,
                    onGenderSelected: (value) => ref
                        .read(adminAppointmentGenderFilterProvider.notifier)
                        .select(value),
                  ),
                ),
                Expanded(
                  child: listAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: AdminAppointmentsLoading(),
                    ),
                    error: (error, _) => AdminAppointmentsErrorState(
                      message: error is AdminAppointmentsException
                          ? error.message
                          : 'Unable to load appointments.',
                      onRetry: _invalidateData,
                    ),
                    data: (appointments) {
                      if (appointments.isEmpty) {
                        return AdminAppointmentsEmptyState(
                          message: hasFilters
                              ? 'No appointments match your filters.'
                              : 'No appointments have been booked yet.',
                          onClearFilters: hasFilters ? _clearFilters : null,
                        );
                      }
                      return RefreshIndicator(
                        onRefresh: () async {
                          _invalidateData();
                          try {
                            await ref.read(adminAppointmentsListProvider.future);
                          } catch (_) {}
                        },
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: appointments.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final appointment = appointments[index];
                            final isPending = appointment.status ==
                                AdminAppointmentStatus.pending;
                            final isConfirmed = appointment.status ==
                                AdminAppointmentStatus.confirmed;

                            return AdminAppointmentCard(
                              appointment: appointment,
                              busy: _busyIds
                                  .contains(appointment.appointmentId),
                              onTap: () => showAdminAppointmentDetailSheet(
                                context,
                                appointment,
                              ),
                              onAccept:
                                  isPending ? () => _confirm(appointment) : null,
                              onReject:
                                  isPending ? () => _reject(appointment) : null,
                              onComplete: isConfirmed
                                  ? () => _complete(appointment)
                                  : null,
                            );
                          },
                        ),
                      );
                    },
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