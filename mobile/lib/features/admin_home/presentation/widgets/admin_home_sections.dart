import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../admin_appointments/data/admin_appointment_models.dart';
import '../../../admin_appointments/presentation/widgets/admin_appointment_widgets.dart';
import '../../../services/presentation/widgets/service_card.dart'
    show formatLkrPrice;

/// Figma `01 Admin Home.png` Pending Requests section.
class AdminPendingRequestsSection extends StatelessWidget {
  final List<AdminAppointment> requests;
  final Set<String> busyIds;
  final VoidCallback onViewAll;
  final ValueChanged<AdminAppointment> onAccept;
  final ValueChanged<AdminAppointment> onReject;
  final ValueChanged<AdminAppointment>? onCall;
  final ValueChanged<AdminAppointment> onTap;

  const AdminPendingRequestsSection({
    super.key,
    required this.requests,
    required this.busyIds,
    required this.onViewAll,
    required this.onAccept,
    required this.onReject,
    this.onCall,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                'Pending Requests',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFCEFD3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${requests.length}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldMuted,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onViewAll,
              child: Text(
                'See All',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (requests.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'No pending booking requests right now.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                color: AppColors.neutralSubtext,
              ),
            ),
          )
        else
          ...requests.map(
            (appointment) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _FigmaPendingRequestCard(
                appointment: appointment,
                busy: busyIds.contains(appointment.appointmentId),
                onTap: () => onTap(appointment),
                onAccept: () => onAccept(appointment),
                onReject: () => onReject(appointment),
                onCall: onCall != null ? () => onCall!(appointment) : null,
              ),
            ),
          ),
      ],
    );
  }
}

/// Figma `01 Admin Home.png` Today's Schedule section.
class AdminTodayScheduleSection extends StatelessWidget {
  final List<AdminAppointment> appointments;
  final VoidCallback onViewAll;
  final ValueChanged<AdminAppointment>? onCall;
  final ValueChanged<AdminAppointment> onTap;

  const AdminTodayScheduleSection({
    super.key,
    required this.appointments,
    required this.onViewAll,
    this.onCall,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                "Today's Schedule",
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFECEAE4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${appointments.length}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.neutralSubtext,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onViewAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View All',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (appointments.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'No appointments scheduled for today.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                color: AppColors.neutralSubtext,
              ),
            ),
          )
        else
          ...appointments.take(5).map(
                (appointment) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _FigmaTodayScheduleCard(
                    appointment: appointment,
                    onTap: () => onTap(appointment),
                    onCall: onCall != null ? () => onCall!(appointment) : null,
                  ),
                ),
              ),
      ],
    );
  }
}

class _FigmaPendingRequestCard extends StatelessWidget {
  final AdminAppointment appointment;
  final bool busy;
  final VoidCallback onTap;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback? onCall;

  const _FigmaPendingRequestCard({
    required this.appointment,
    required this.busy,
    required this.onTap,
    required this.onAccept,
    required this.onReject,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final customerName = appointment.customer?.fullName ?? 'Walk-in Client';
    final phone = appointment.customer?.phone ?? '';
    final serviceTitle = appointment.service?.name ??
        appointment.offer?.title ??
        'Salon Service';
    final timeRange =
        '${formatAdminTime(appointment.startTime)} - ${formatAdminTime(appointment.endTime)}';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: InkWell(
        key: Key('admin_appt_card_${appointment.appointmentId}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      AppImages.forStylist(
                        appointment.customerGender.apiValue,
                        name: customerName,
                      ),
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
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
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (phone.isNotEmpty)
                          Text(
                            phone,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                        Text(
                          'Belihuloya',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onCall != null)
                    InkWell(
                      onTap: onCall,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE5E3DD)),
                        ),
                        child: const Icon(
                          Icons.call_outlined,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              // Inner grey details pill (Figma Exact)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F5F2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            serviceTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            timeRange,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatLkrPrice(appointment.totalAmount),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: Key(
                        'admin_appt_reject_${appointment.appointmentId}',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: Color(0xFFE0DDD6)),
                        minimumSize: const Size.fromHeight(42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: busy ? null : onReject,
                      child: Text(
                        'Reject',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      key: Key(
                        'admin_appt_accept_${appointment.appointmentId}',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: busy ? null : onAccept,
                      child: Text(
                        'Accept',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FigmaTodayScheduleCard extends StatelessWidget {
  final AdminAppointment appointment;
  final VoidCallback onTap;
  final VoidCallback? onCall;

  const _FigmaTodayScheduleCard({
    required this.appointment,
    required this.onTap,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final customerName = appointment.customer?.fullName ?? 'Walk-in Client';
    final phone = appointment.customer?.phone ?? '';
    final serviceTitle = appointment.service?.name ??
        appointment.offer?.title ??
        'Salon Service';
    final stylistName = appointment.stylist?.name ?? 'Salon Stylist';
    final timeRange =
        '${formatAdminTime(appointment.startTime)} - ${formatAdminTime(appointment.endTime)}';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: Key('admin_today_card_${appointment.appointmentId}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipOval(
                    child: Image.asset(
                      AppImages.forStylist(
                        appointment.customerGender.apiValue,
                        name: customerName,
                      ),
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F2EE),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            timeRange,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          customerName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (phone.isNotEmpty)
                          Text(
                            phone,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onCall != null)
                    InkWell(
                      onTap: onCall,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE5E3DD)),
                        ),
                        child: const Icon(
                          Icons.call_outlined,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: Color(0xFFF0EFEA)),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$serviceTitle · Stylist: $stylistName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatLkrPrice(appointment.totalAmount),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
