import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../data/customer_notification_models.dart';

class NotificationFilterChips extends StatelessWidget {
  final CustomerNotificationFilter selected;
  final int unreadCount;
  final ValueChanged<CustomerNotificationFilter> onSelected;

  const NotificationFilterChips({
    super.key,
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Chip(
          key: const Key('customer_notifications_filter_all'),
          label: 'All',
          selected: selected == CustomerNotificationFilter.all,
          onTap: () => onSelected(CustomerNotificationFilter.all),
        ),
        const SizedBox(width: 8),
        _Chip(
          key: const Key('customer_notifications_filter_unread'),
          label: unreadCount > 0 ? 'Unread ($unreadCount)' : 'Unread',
          selected: selected == CustomerNotificationFilter.unread,
          onTap: () => onSelected(CustomerNotificationFilter.unread),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.cardBackground,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.label.copyWith(
              fontSize: 13,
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
}