import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../application/customer_notifications_providers.dart';
import '../data/customer_notification_models.dart';
import 'widgets/notification_filter_chips.dart';

class CustomerNotificationsScreen extends ConsumerWidget {
  const CustomerNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(filteredCustomerNotificationsProvider);
    final filter = ref.watch(customerNotificationFilterProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.canvas,
        actions: [
          TextButton(
            key: const Key('customer_notifications_mark_all'),
            onPressed: unreadCount > 0
                ? () => ref
                    .read(customerNotificationsProvider.notifier)
                    .markAllRead()
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: NotificationFilterChips(
              selected: filter,
              unreadCount: unreadCount,
              onSelected: (value) => ref
                  .read(customerNotificationFilterProvider.notifier)
                  .state = value,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref
                  .read(customerNotificationsProvider.notifier)
                  .refresh(),
              child: notifications.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, _) => ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(child: Text(error.toString())),
                    ),
                  ],
                ),
                data: (items) => items.isEmpty
                    ? ListView(
                        children: [
                          const SizedBox(height: 120),
                          const Icon(
                            Icons.notifications_none,
                            size: 52,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            filter == CustomerNotificationFilter.unread
                                ? 'No unread notifications'
                                : 'No notifications',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Card(
                            key: Key('customer_notification_${item.id}'),
                            color: item.isRead
                                ? AppColors.cardBackground
                                : AppColors.secondary,
                            child: ListTile(
                              onTap: () => ref
                                  .read(customerNotificationsProvider.notifier)
                                  .markRead(item.id),
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primary,
                                child: Icon(
                                  _iconFor(item.type),
                                  color: AppColors.accent,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                item.title,
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: item.isRead
                                      ? FontWeight.w500
                                      : FontWeight.w800,
                                ),
                              ),
                              subtitle: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.message),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatNotificationRelativeTime(
                                      item.createdAt,
                                    ),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: AppColors.neutralSubtext,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: item.isRead
                                  ? null
                                  : const Icon(
                                      Icons.circle,
                                      size: 10,
                                      color: AppColors.accent,
                                    ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(CustomerNotificationType type) {
    switch (type) {
      case CustomerNotificationType.offer:
        return Icons.local_offer_outlined;
      case CustomerNotificationType.points:
        return Icons.stars_outlined;
      case CustomerNotificationType.system:
        return Icons.info_outline;
      case CustomerNotificationType.booking:
        return Icons.calendar_today_outlined;
    }
  }
}