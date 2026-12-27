import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/admin_notifications_models.dart';
import '../data/admin_notifications_repository.dart';

final adminNotificationsRepositoryProvider =
    Provider<AdminNotificationsRepository>((ref) {
  return AdminNotificationsRepository(ref.watch(apiClientProvider));
});

class AdminNotificationsNotifier
    extends AsyncNotifier<List<AdminNotificationItem>> {
  @override
  Future<List<AdminNotificationItem>> build() {
    return ref.read(adminNotificationsRepositoryProvider).fetchNotifications();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(adminNotificationsRepositoryProvider).fetchNotifications(),
    );
  }

  Future<void> markRead(String id) async {
    await ref.read(adminNotificationsRepositoryProvider).markAsRead(id);
    final current = state.value ?? const <AdminNotificationItem>[];
    state = AsyncData([
      for (final item in current)
        item.notificationId == id ? item.copyWith(isRead: true) : item,
    ]);
  }

  Future<void> markAllRead() async {
    await ref.read(adminNotificationsRepositoryProvider).markAllAsRead();
    final current = state.value ?? const <AdminNotificationItem>[];
    state = AsyncData([
      for (final item in current) item.copyWith(isRead: true),
    ]);
  }

  Future<void> sendBroadcast({
    required String title,
    required String message,
    required AdminNotificationType type,
  }) async {
    await ref.read(adminNotificationsRepositoryProvider).broadcast(
          title: title,
          message: message,
          type: type,
        );
    await refresh();
  }
}

final adminNotificationsProvider = AsyncNotifierProvider<
    AdminNotificationsNotifier, List<AdminNotificationItem>>(
  AdminNotificationsNotifier.new,
);
