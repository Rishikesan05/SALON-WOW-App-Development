import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../application/customer_notifications_providers.dart';
import '../data/customer_notification_models.dart';

class CustomerNotificationsScreen extends ConsumerWidget {
  const CustomerNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(customerNotificationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.canvas,
        actions: [
          TextButton(
            key: const Key('customer_notifications_mark_all'),
            onPressed: notifications.hasValue
                ? () =>
                    ref.read(customerNotificationsProvider.notifier).markAllRead()
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async =>
            ref.read(customerNotificationsProvider.notifier).refresh(),
        child: notifications.when(
          loading: () => const Center(child: CircularProgressIndicator()),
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
                  children: const [
                    SizedBox(height: 120),
                    Icon(Icons.notifications_none,
                        size: 52, color: AppColors.textSecondary),
                    SizedBox(height: 12),
                    Text('No notifications',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        )),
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
                        subtitle: Text(item.message),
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
