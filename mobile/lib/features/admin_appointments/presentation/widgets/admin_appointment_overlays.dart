import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../services/presentation/widgets/service_card.dart'
    show formatLkrPrice;
import '../../data/admin_appointment_models.dart';
import 'admin_appointment_widgets.dart';

/// Opens a compact bottom sheet with full appointment details.
Future<void> showAdminAppointmentDetailSheet(
  BuildContext context,
  AdminAppointment appointment,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.cardBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => AdminAppointmentDetailSheet(appointment: appointment),
  );
}

class AdminAppointmentDetailSheet extends StatelessWidget {
  final AdminAppointment appointment;

  const AdminAppointmentDetailSheet({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final customer = appointment.customer;
    final stylist = appointment.stylist;

    return SafeArea(
      child: Padding(
        key: const Key('admin_appt_detail_sheet'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Appointment #${appointment.appointmentId}',
                      style: AppTextStyles.heading2,
                    ),
                  ),
                  AdminAppointmentStatusBadge(status: appointment.status),
                ],
              ),
              const SizedBox(height: 14),
              _DetailRow(
                label: 'Service / Offer',
                value: appointment.itemTitle,
              ),
              _DetailRow(
                label: 'Date & Time',
                value: formatAdminAppointmentSlot(appointment),
              ),
              _DetailRow(
                label: 'Customer',
                value: customer == null
                    ? 'Customer'
                    : '${customer.fullName}\n${customer.phone}${customer.email.trim().isEmpty ? '' : '\n${customer.email}'}',
              ),
              if (customer != null && customer.loyaltyTier.trim().isNotEmpty)
                _DetailRow(
                  label: 'Loyalty Tier',
                  value: customer.loyaltyTier,
                ),
              if (stylist != null)
                _DetailRow(
                  label: 'Stylist',
                  value: '${stylist.name} · ${stylist.title}',
                ),
              _DetailRow(
                label: 'Payment',
                value: appointment.paymentType == AdminPaymentType.wowPoints
                    ? '${appointment.pointsToAward} pts'
                    : '${formatLkrPrice(appointment.totalAmount)} · ${appointment.paymentType.label}',
              ),
              if (appointment.pointsToAward > 0 &&
                  appointment.paymentType != AdminPaymentType.wowPoints)
                _DetailRow(
                  label: 'Points to Award',
                  value: '+${appointment.pointsToAward} pts',
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.neutralSubtext,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

/// Prompts the admin for an optional rejection reason.
/// Returns the reason (possibly empty) on confirm, or `null` when cancelled.
Future<String?> showRejectAppointmentDialog(
  BuildContext context, {
  required String appointmentId,
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => _RejectAppointmentDialog(
      appointmentId: appointmentId,
    ),
  );
}

class _RejectAppointmentDialog extends StatefulWidget {
  final String appointmentId;

  const _RejectAppointmentDialog({required this.appointmentId});

  @override
  State<_RejectAppointmentDialog> createState() =>
      _RejectAppointmentDialogState();
}

class _RejectAppointmentDialogState extends State<_RejectAppointmentDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject Appointment'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Decline #${widget.appointmentId}. You can add an optional reason for the customer.',
            style: AppTextStyles.bodyMedium.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('admin_appt_reject_reason_field'),
            controller: _controller,
            maxLength: 255,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'Reason (optional)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          key: const Key('admin_appt_reject_confirm_button'),
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.errorMaterial,
            foregroundColor: AppColors.cardBackground,
          ),
          child: const Text('Reject'),
        ),
      ],
    );
  }
}

/// Confirms marking a confirmed appointment as completed.
Future<bool> showCompleteAppointmentDialog(
  BuildContext context, {
  required String appointmentId,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Complete Appointment?'),
      content: Text(
        'Mark #$appointmentId as completed? This will award WOW points and AI credits to the customer.',
        style: AppTextStyles.bodyMedium.copyWith(fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          key: const Key('admin_appt_complete_confirm_button'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            foregroundColor: AppColors.cardBackground,
          ),
          child: const Text('Complete'),
        ),
      ],
    ),
  );
  return result ?? false;
}