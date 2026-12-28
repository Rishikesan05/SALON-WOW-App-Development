import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/widgets/admin_bottom_nav_bar.dart';
import '../../admin_appointments/application/admin_appointments_providers.dart';
import '../../admin_appointments/data/admin_appointment_models.dart';
import '../../admin_appointments/presentation/widgets/admin_appointment_overlays.dart';
import '../../admin_appointments/presentation/widgets/admin_appointment_widgets.dart';
import '../../auth/application/auth_providers.dart';
import '../application/admin_home_providers.dart';
import 'widgets/admin_home_sections.dart';

/// Figma `01 Admin Home.png` exact implementation:
/// Brand header -> Date & Greeting -> Single "Today's Operations" card with
/// "Block Day" CTA -> Pending Requests cards (Reject/Accept + Call) ->
/// Today's Schedule cards -> 5-tab floating AdminBottomNavBar.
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

  void _callCustomer(String? phone) {
    final number = (phone ?? '').trim();
    if (number.isEmpty) return;
    Clipboard.setData(ClipboardData(text: number));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Customer phone copied: $number')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider)?.user;
    final summaryAsync = ref.watch(adminDashboardSummaryProvider);
    final pendingAsync = ref.watch(adminPendingRequestsPreviewProvider);
    final todayAsync = ref.watch(adminTodayAppointmentsProvider);

    final hour = DateTime.now().hour;
    final salutation = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final firstName = user?.firstName ?? 'Admin';
    final avatarInitial =
        firstName.isNotEmpty ? firstName.substring(0, 1).toUpperCase() : 'A';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 0),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                // Figma Header: Logo + SALON WOW + Bell (amber dot) + Black Avatar Circle
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  decoration: const BoxDecoration(
                    color: AppColors.canvas,
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFECEAE4)),
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          AppImages.logo,
                          width: 34,
                          height: 34,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'SALON WOW',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const Spacer(),
                      Stack(
                        children: [
                          IconButton(
                            key: const Key('admin_home_notifications_button'),
                            tooltip: 'Notifications',
                            onPressed: () =>
                                context.push('/admin/notifications'),
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              size: 24,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Positioned(
                            right: 11,
                            top: 11,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        key: const Key('admin_home_profile_button'),
                        onTap: () => context.go('/admin/profile'),
                        child: Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            avatarInitial,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Body matching Figma `01 Admin Home.png`
                Expanded(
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
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                      children: [
                        // Date & Greeting
                        Text(
                          formatAdminDate(DateTime.now()),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppColors.neutralSubtext,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$salutation, $firstName',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Unified Today's Operations Card (Figma Exact)
                        summaryAsync.when(
                          loading: () => _TodayOperationsCard(
                            scheduledToday: 0,
                            pendingRequests: 0,
                            onBlockDay: () =>
                                context.push('/admin/schedule-blocks'),
                          ),
                          error: (_, __) => Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.errorContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Unable to load dashboard summary.',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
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
                          data: (summary) => _TodayOperationsCard(
                            scheduledToday: summary.todayAppointments,
                            pendingRequests: summary.pendingRequests,
                            onBlockDay: () =>
                                context.push('/admin/schedule-blocks'),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Pending Requests Section
                        pendingAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                          error: (_, __) => Text(
                            'Unable to load pending requests.',
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                          data: (requests) => AdminPendingRequestsSection(
                            requests: requests,
                            busyIds: _busyIds,
                            onViewAll: () => context.go('/admin/appointments'),
                            onAccept: _accept,
                            onReject: _reject,
                            onCall: (a) => _callCustomer(a.customer?.phone),
                            onTap: (appointment) =>
                                showAdminAppointmentDetailSheet(
                              context,
                              appointment,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Today's Schedule Section
                        todayAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                          error: (_, __) => Text(
                            "Unable to load today's schedule.",
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                          data: (appointments) => AdminTodayScheduleSection(
                            appointments: appointments,
                            onViewAll: () => context.go('/admin/appointments'),
                            onCall: (a) => _callCustomer(a.customer?.phone),
                            onTap: (appointment) =>
                                showAdminAppointmentDetailSheet(
                              context,
                              appointment,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _TodayOperationsCard extends StatelessWidget {
  final int scheduledToday;
  final int pendingRequests;
  final VoidCallback onBlockDay;

  const _TodayOperationsCard({
    required this.scheduledToday,
    required this.pendingRequests,
    required this.onBlockDay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('admin_home_operations_card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Operations",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '09:00 AM - 07:00 PM',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                key: const Key('admin_home_block_day_button'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: Color(0xFFE2E0DA)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onBlockDay,
                icon: const Icon(
                  Icons.event_busy_rounded,
                  size: 16,
                  color: AppColors.error,
                ),
                label: Text(
                  'Block Day',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF0EFEA)),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$scheduledToday',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Scheduled Today',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.neutralSubtext,
                ),
              ),
              const Text(
                '•',
                style: TextStyle(color: AppColors.dotGray),
              ),
              Text(
                '$pendingRequests',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accent,
                ),
              ),
              Text(
                'Pending Requests',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.neutralSubtext,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
