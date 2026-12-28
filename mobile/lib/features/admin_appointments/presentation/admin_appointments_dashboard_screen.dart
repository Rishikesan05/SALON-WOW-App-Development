import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 1),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Appointments Dashboard',
          style: AppTextStyles.heading2,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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