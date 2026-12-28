import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/customer_notification_models.dart';
import '../data/customer_notifications_repository.dart';

final customerNotificationsRepositoryProvider =
    Provider<CustomerNotificationsRepository>((ref) {
  return CustomerNotificationsRepository(ref.watch(apiClientProvider));
});

class CustomerNotificationsNotifier
    extends AsyncNotifier<List<CustomerNotification>> {
  @override
  Future<List<CustomerNotification>> build() {
    return ref
        .read(customerNotificationsRepositoryProvider)
        .fetchNotifications();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(customerNotificationsRepositoryProvider)
          .fetchNotifications(),
    );
  }

  Future<void> markRead(String id) async {
    await ref.read(customerNotificationsRepositoryProvider).markAsRead(id);
    state = AsyncData([
      for (final item in state.value ?? const <CustomerNotification>[])
        item.id == id ? item.copyWith(isRead: true) : item,
    ]);
  }

  Future<void> markAllRead() async {
    await ref.read(customerNotificationsRepositoryProvider).markAllAsRead();
    state = AsyncData([
      for (final item in state.value ?? const <CustomerNotification>[])
        item.copyWith(isRead: true),
    ]);
  }
}

final customerNotificationsProvider = AsyncNotifierProvider<
    CustomerNotificationsNotifier, List<CustomerNotification>>(
  CustomerNotificationsNotifier.new,
);

/// Active filter tab on the Customer Notifications screen.
final customerNotificationFilterProvider =
    StateProvider<CustomerNotificationFilter>(
  (ref) => CustomerNotificationFilter.all,
);

/// Notifications after applying the active filter tab.
final filteredCustomerNotificationsProvider =
    Provider<AsyncValue<List<CustomerNotification>>>((ref) {
  final async = ref.watch(customerNotificationsProvider);
  final filter = ref.watch(customerNotificationFilterProvider);
  return async.whenData((items) {
    if (filter == CustomerNotificationFilter.all) return items;
    return items.where((n) => !n.isRead).toList();
  });
});

/// Number of unread notifications currently in state (for the tab badge).
final unreadNotificationCountProvider = Provider<int>((ref) {
  final async = ref.watch(customerNotificationsProvider);
  return async.maybeWhen(
    data: (items) => items.where((n) => !n.isRead).length,
    orElse: () => 0,
  );
});