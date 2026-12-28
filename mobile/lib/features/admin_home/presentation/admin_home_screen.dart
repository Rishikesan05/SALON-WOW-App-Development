import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/admin_bottom_nav_bar.dart';
import '../../admin_appointments/application/admin_appointments_providers.dart';
import '../../admin_appointments/data/admin_appointment_models.dart';
import '../../admin_appointments/presentation/widgets/admin_appointment_overlays.dart';
import '../../admin_appointments/presentation/widgets/admin_appointment_widgets.dart';
import '../application/admin_home_providers.dart';
import 'widgets/admin_home_sections.dart';
import 'widgets/admin_home_widgets.dart';

/// Central Admin Studio hub with summary, quick actions, pending requests and today's schedule.
class AdminHomeScreen extends ConsumerStatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen> {
  final Set<String> _busyIds = <String>{};

  void _invalidateAll() {
    ref.invalidate(adminDashboardSummaryProvider);
    ref.invalidate(adminPendingCountProvider);
    ref.invalidate(adminPendingRequestsPreviewProvider);
    ref.invalidate(adminTodayAppointmentsProvider);
    ref.invalidate(adminAppointmentsListProvider);
    ref.invalidate(adminAppointmentsPageProvider);
  }

  Future<void> _accept(AdminAppointment appointment) async {
    final id = appointment.appointmentId;
    if (_busyIds.contains(id)) return;
    setState(() => _busyIds.add(id));
    try {
      await ref
          .read(adminAppointmentsRepositoryProvider)
          .confirmAppointment(id);
      _invalidateAll();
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
      _invalidateAll();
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

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(adminDashboardSummaryProvider);
    final pendingAsync = ref.watch(adminPendingRequestsPreviewProvider);
    final todayAsync = ref.watch(adminTodayAppointmentsProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                AppImages.logo,
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text('SALON WOW', style: AppTextStyles.heading2),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('admin_home_notifications_button'),
            tooltip: 'Notifications & Broadcasts',
            onPressed: () => context.push('/admin/notifications'),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            key: const Key('admin_home_profile_button'),
            tooltip: 'Admin Profile',
            onPressed: () => context.push('/admin/profile'),
            icon: const Icon(Icons.badge_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 0),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: RefreshIndicator(
              onRefresh: () async {
                _invalidateAll();
                try {
                  await Future.wait([
                    ref.read(adminDashboardSummaryProvider.future),
                    ref.read(adminPendingRequestsPreviewProvider.future),
                    ref.read(adminTodayAppointmentsProvider.future),
                  ]);
                } catch (_) {}
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  const AdminHomeGreeting(),
                  const SizedBox(height: 12),
                  Container(
                    key: const Key('admin_home_hours_card'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.schedule_rounded,
                            color: AppColors.accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'STUDIO HOURS · OPEN',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 10.5,
                                  letterSpacing: 0.9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '09:00 AM – 07:00 PM',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          key: const Key('admin_home_block_schedule_cta'),
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () =>
                              context.push('/admin/schedule-blocks'),
                          child: const Text(
                            'Block Time',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  summaryAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, __) => Container(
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
                            onPressed: _invalidateAll,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                    data: (summary) =>
                        AdminDashboardSummaryStrip(summary: summary),
                  ),
                  const SizedBox(height: 20),
                  const AdminHomeSectionHeader(title: 'Quick Actions'),
                  const SizedBox(height: 10),
                  const AdminQuickActionsGrid(),
                  const SizedBox(height: 20),
                  pendingAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, __) => Text(
                      'Unable to load pending requests.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                    data: (requests) => AdminPendingRequestsSection(
                      requests: requests,
                      busyIds: _busyIds,
                      onViewAll: () => context.push('/admin/appointments'),
                      onAccept: _accept,
                      onReject: _reject,
                      onTap: (appointment) =>
                          showAdminAppointmentDetailSheet(context, appointment),
                    ),
                  ),
                  const SizedBox(height: 20),
                  todayAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, __) => Text(
                      "Unable to load today's schedule.",
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                    data: (appointments) => AdminTodayScheduleSection(
                      appointments: appointments,
                      onViewAll: () => context.push('/admin/appointments'),
                      onTap: (appointment) =>
                          showAdminAppointmentDetailSheet(context, appointment),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}