import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../services/presentation/widgets/service_card.dart'
    show formatLkrPrice;
import '../../data/admin_appointment_models.dart';

const _weekdaysShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _monthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// `Thu, 24 Sep 2026`
String formatAdminDate(DateTime dt) {
  return '${_weekdaysShort[dt.weekday - 1]}, ${dt.day} '
      '${_monthsShort[dt.month - 1]} ${dt.year}';
}

/// `09:30 AM`
String formatAdminTime(DateTime dt) {
  final hour24 = dt.hour;
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final period = hour24 >= 12 ? 'PM' : 'AM';
  return '${_two(hour12)}:${_two(dt.minute)} $period';
}

/// `Thu, 24 Sep 2026 · 09:30 AM – 10:15 AM`
String formatAdminAppointmentSlot(AdminAppointment appointment) {
  final sameDay = appointment.startTime.year == appointment.endTime.year &&
      appointment.startTime.month == appointment.endTime.month &&
      appointment.startTime.day == appointment.endTime.day;

  if (sameDay) {
    return '${formatAdminDate(appointment.startTime)} · '
        '${formatAdminTime(appointment.startTime)} – '
        '${formatAdminTime(appointment.endTime)}';
  }
  return '${formatAdminDate(appointment.startTime)} – '
      '${formatAdminDate(appointment.endTime)}';
}

/// Status badge for an appointment.
class AdminAppointmentStatusBadge extends StatelessWidget {
  final AdminAppointmentStatus status;

  const AdminAppointmentStatusBadge({super.key, required this.status});

  Color _bg() {
    switch (status) {
      case AdminAppointmentStatus.pending:
        return AppColors.accent.withValues(alpha: 0.18);
      case AdminAppointmentStatus.confirmed:
        return AppColors.info.withValues(alpha: 0.16);
      case AdminAppointmentStatus.completed:
        return AppColors.success.withValues(alpha: 0.14);
      case AdminAppointmentStatus.rejected:
        return AppColors.errorContainer;
    }
  }

  Color _fg() {
    switch (status) {
      case AdminAppointmentStatus.pending:
        return AppColors.goldMuted;
      case AdminAppointmentStatus.confirmed:
        return AppColors.info;
      case AdminAppointmentStatus.completed:
        return AppColors.success;
      case AdminAppointmentStatus.rejected:
        return AppColors.onErrorContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _bg(),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _fg(),
        ),
      ),
    );
  }
}

/// Single metric card used in the admin dashboard summary strip.
class AdminMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const AdminMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.accent = AppColors.goldMuted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.neutralSubtext,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.heading3.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dashboard summary strip shown at the top of the admin appointments screen.
class AdminDashboardSummaryStrip extends StatelessWidget {
  final AdminDashboardSummary summary;

  const AdminDashboardSummaryStrip({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's Operations",
          style: AppTextStyles.heading3.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.15,
          children: [
            AdminMetricCard(
              label: 'Scheduled Today',
              value: '${summary.todayAppointments}',
              icon: Icons.calendar_today_outlined,
              accent: AppColors.textPrimary,
            ),
            AdminMetricCard(
              label: 'Pending Requests',
              value: '${summary.pendingRequests}',
              icon: Icons.pending_actions_outlined,
              accent: AppColors.goldMuted,
            ),
            AdminMetricCard(
              label: 'Completed',
              value: '${summary.completedAppointments}',
              icon: Icons.check_circle_outline_rounded,
              accent: AppColors.success,
            ),
            AdminMetricCard(
              label: 'Cash Revenue',
              value: formatLkrPrice(summary.totalCashRevenueLkr),
              icon: Icons.payments_outlined,
              accent: AppColors.accent,
            ),
          ],
        ),
      ],
    );
  }
}

/// Status + gender filter chips for the admin appointments list.
class AdminAppointmentFilterChips extends StatelessWidget {
  final AdminAppointmentStatus? selectedStatus;
  final ValueChanged<AdminAppointmentStatus?> onStatusSelected;
  final AdminGender? selectedGender;
  final ValueChanged<AdminGender?> onGenderSelected;

  const AdminAppointmentFilterChips({
    super.key,
    required this.selectedStatus,
    required this.onStatusSelected,
    required this.selectedGender,
    required this.onGenderSelected,
  });

  Widget _chip({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? AppColors.primary : AppColors.cardBackground,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: key,
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.label.copyWith(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? AppColors.cardBackground
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statuses = <AdminAppointmentStatus?>[
      null,
      ...AdminAppointmentStatus.values,
    ];
    final genders = <AdminGender?>[
      null,
      AdminGender.male,
      AdminGender.female,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: statuses.map((status) {
              final label = status?.label ?? 'All';
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _chip(
                  key: Key('admin_appt_status_chip_$label'),
                  label: label,
                  selected: selectedStatus == status,
                  onTap: () => onStatusSelected(status),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: genders.map((gender) {
              final label = gender?.label ?? 'All Genders';
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _chip(
                  key: Key('admin_appt_gender_chip_$label'),
                  label: label,
                  selected: selectedGender == gender,
                  onTap: () => onGenderSelected(gender),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class AdminAppointmentsEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onClearFilters;

  const AdminAppointmentsEmptyState({
    super.key,
    required this.message,
    this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_note_rounded,
                size: 28,
                color: AppColors.goldMuted,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No appointments found',
              textAlign: TextAlign.center,
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.neutralSubtext,
              ),
            ),
            if (onClearFilters != null) ...[
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: onClearFilters,
                child: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AdminAppointmentsErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AdminAppointmentsErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.errorContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 28,
                color: AppColors.onErrorContainer,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to load appointments',
              textAlign: TextAlign.center,
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.neutralSubtext,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.cardBackground,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Retry',
                style: AppTextStyles.button.copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminAppointmentsLoading extends StatelessWidget {
  final int itemCount;

  const AdminAppointmentsLoading({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: 140,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
      ),
    );
  }
}