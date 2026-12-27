import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../services/presentation/widgets/service_card.dart'
    show formatLkrPrice;
import '../../data/admin_appointment_models.dart';
import 'admin_appointment_widgets.dart';

/// Admin card for an appointment with status-aware Accept / Reject / Complete actions.
class AdminAppointmentCard extends StatelessWidget {
  final AdminAppointment appointment;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onComplete;
  final bool busy;

  const AdminAppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.onAccept,
    this.onReject,
    this.onComplete,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final customer = appointment.customer;
    final stylist = appointment.stylist;
    final isPending = appointment.status == AdminAppointmentStatus.pending;
    final isConfirmed = appointment.status == AdminAppointmentStatus.confirmed;

    final showAccept = isPending && onAccept != null;
    final showReject = isPending && onReject != null;
    final showComplete = isConfirmed && onComplete != null;
    final hasActions = showAccept || showReject || showComplete;

    return Container(
      key: Key('admin_appt_card_${appointment.appointmentId}'),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#${appointment.appointmentId}',
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.neutralSubtext,
                        ),
                      ),
                    ),
                    const Spacer(),
                    AdminAppointmentStatusBadge(status: appointment.status),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  appointment.itemTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _ApptMeta(
                      icon: Icons.person_outline_rounded,
                      label: appointment.customerName,
                    ),
                    if (customer != null && customer.phone.trim().isNotEmpty)
                      _ApptMeta(
                        icon: Icons.phone_outlined,
                        label: customer.phone,
                      ),
                    if (stylist != null && stylist.name.trim().isNotEmpty)
                      _ApptMeta(
                        icon: Icons.content_cut_rounded,
                        label: stylist.name,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: AppColors.neutralSubtext,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        formatAdminAppointmentSlot(appointment),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 12,
                          color: AppColors.neutralSubtext,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appointment.paymentType == AdminPaymentType.wowPoints
                                ? '${appointment.pointsToAward} pts'
                                : formatLkrPrice(appointment.totalAmount),
                            style: AppTextStyles.label.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            appointment.paymentType.label,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 11,
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (busy)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else if (hasActions)
                      Wrap(
                        spacing: 8,
                        children: [
                          if (showReject)
                            OutlinedButton(
                              key: Key(
                                'admin_appt_reject_${appointment.appointmentId}',
                              ),
                              onPressed: onReject,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.errorMaterial,
                                side: const BorderSide(
                                  color: AppColors.errorMaterial,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Reject'),
                            ),
                          if (showAccept)
                            ElevatedButton(
                              key: Key(
                                'admin_appt_accept_${appointment.appointmentId}',
                              ),
                              onPressed: onAccept,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.cardBackground,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Accept'),
                            ),
                          if (showComplete)
                            ElevatedButton(
                              key: Key(
                                'admin_appt_complete_${appointment.appointmentId}',
                              ),
                              onPressed: onComplete,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                foregroundColor: AppColors.cardBackground,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Complete'),
                            ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ApptMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ApptMeta({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.neutralSubtext),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12,
            color: AppColors.neutralSubtext,
          ),
        ),
      ],
    );
  }
}