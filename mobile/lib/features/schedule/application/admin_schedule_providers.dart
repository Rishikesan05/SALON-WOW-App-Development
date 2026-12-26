import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/salon_schedule_repository.dart';
import '../data/schedule_block_models.dart';

/// Schedule blocks repository backed by the shared [apiClientProvider].
final salonScheduleRepositoryProvider = Provider<SalonScheduleRepository>(
  (ref) => SalonScheduleRepository(ref.watch(apiClientProvider)),
);

/// Selected restriction-type filter (`null` represents "All").
class AdminScheduleTypeFilterNotifier extends Notifier<ScheduleBlockType?> {
  @override
  ScheduleBlockType? build() => null;

  void select(ScheduleBlockType? type) => state = type;

  void clear() => state = null;
}

final adminScheduleTypeFilterProvider =
    NotifierProvider<AdminScheduleTypeFilterNotifier, ScheduleBlockType?>(
  AdminScheduleTypeFilterNotifier.new,
);

/// All schedule blocks from `GET /salon/schedule-blocks`.
/// Invalidate this provider after create or remove to refresh the list.
final adminScheduleBlocksProvider =
    FutureProvider<List<ScheduleBlock>>((ref) {
  return ref.watch(salonScheduleRepositoryProvider).fetchScheduleBlocks();
});