import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../admin_appointments/data/admin_appointment_models.dart';
import '../../../admin_appointments/presentation/widgets/admin_appointment_card.dart';
import 'admin_home_widgets.dart';

/// Pending appointment requests preview section.
class AdminPendingRequestsSection extends StatelessWidget {
  final List<AdminAppointment> requests;
  final Set<String> busyIds;
  final VoidCallback onViewAll;
  final ValueChanged<AdminAppointment> onAccept;
  final ValueChanged<AdminAppointment> onReject;
  final ValueChanged<AdminAppointment> onTap;

  const AdminPendingRequestsSection({
    super.key,
    required this.requests,
    required this.busyIds,
    required this.onViewAll,
    required this.onAccept,
    required this.onReject,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminHomeSectionHeader(
          title: 'Pending Requests',
          actionLabel: 'See All',
          onAction: onViewAll,
        ),
        const SizedBox(height: 8),
        if (requests.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
            ),
            child: Text(
              'No pending booking requests right now.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.neutralSubtext,
              ),
            ),
          )
        else
          ...requests.map(
            (appointment) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AdminAppointmentCard(
                appointment: appointment,
                busy: busyIds.contains(appointment.appointmentId),
                onTap: () => onTap(appointment),
                onAccept: () => onAccept(appointment),
                onReject: () => onReject(appointment),
              ),
            ),
          ),
      ],
    );
  }
}

/// Today's schedule preview section.
class AdminTodayScheduleSection extends StatelessWidget {
  final List<AdminAppointment> appointments;
  final VoidCallback onViewAll;
  final ValueChanged<AdminAppointment> onTap;

  const AdminTodayScheduleSection({
    super.key,
    required this.appointments,
    required this.onViewAll,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminHomeSectionHeader(
          title: "Today's Schedule",
          actionLabel: 'View All',
          onAction: onViewAll,
        ),
        const SizedBox(height: 8),
        if (appointments.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
            ),
            child: Text(
              'No appointments scheduled for today.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.neutralSubtext,
              ),
            ),
          )
        else
          ...appointments.take(5).map(
                (appointment) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AdminAppointmentCard(
                    appointment: appointment,
                    onTap: () => onTap(appointment),
                  ),
                ),
              ),
      ],
    );
  }
}