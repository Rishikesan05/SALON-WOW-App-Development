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
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        actions: [
          TextButton(
            key: const Key('customer_notifications_mark_all'),
            onPressed: unreadCount > 0
                ? () => ref
                    .read(customerNotificationsProvider.notifier)
                    .markAllRead()
                : null,
            child: Text(
              'Mark all read',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: unreadCount > 0
                    ? AppColors.textPrimary
                    : const Color(0xFF9C968C),
              ),
            ),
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
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Container(
                            key: Key('customer_notification_${item.id}'),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: item.isRead
                                    ? const Color(0xFFECEAE4)
                                    : AppColors.accent.withValues(alpha: 0.45),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.025),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => ref
                                  .read(customerNotificationsProvider.notifier)
                                  .markRead(item.id),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3F1EC),
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Icon(
                                        _iconFor(item.type),
                                        color: AppColors.textPrimary,
                                        size: 19,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.title,
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 13.5,
                                                    fontWeight: item.isRead
                                                        ? FontWeight.w600
                                                        : FontWeight.w700,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                ),
                                              ),
                                              if (!item.isRead) ...[
                                                const SizedBox(width: 6),
                                                const Icon(
                                                  Icons.circle,
                                                  size: 8,
                                                  color: AppColors.accent,
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            formatNotificationRelativeTime(
                                              item.createdAt,
                                            ),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              color: const Color(0xFF9C968C),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            item.message,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              height: 1.4,
                                              color: const Color(0xFF6B665D),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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