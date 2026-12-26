import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/schedule/application/admin_schedule_providers.dart';
import 'package:salon_wow/features/schedule/data/salon_schedule_repository.dart';
import 'package:salon_wow/features/schedule/data/schedule_block_models.dart';
import 'package:salon_wow/features/schedule/presentation/admin_block_schedule_screen.dart';
import 'package:salon_wow/features/schedule/presentation/widgets/admin_schedule_widgets.dart';

ScheduleBlock _block({
  required String id,
  required String title,
  String? reason,
  required DateTime start,
  required DateTime end,
  bool isFullDay = false,
}) {
  return ScheduleBlock(
    blockId: id,
    salonId: 'salon-1',
    title: title,
    reason: reason,
    startTime: start,
    endTime: end,
    isFullDay: isFullDay,
  );
}

class _FakeSalonScheduleRepository extends SalonScheduleRepository {
  List<ScheduleBlock> blocks;
  Completer<List<ScheduleBlock>>? pendingFetch;
  ScheduleException? errorToThrow;
  int createCalls = 0;
  int removeCalls = 0;
  String? lastCreatedTitle;
  String? lastCreatedReason;
  bool? lastCreatedFullDay;

  _FakeSalonScheduleRepository({List<ScheduleBlock>? blocks})
      : blocks = blocks ?? _defaultBlocks(),
        super(ApiClient());

  static List<ScheduleBlock> _defaultBlocks() {
    final now = DateTime.now();
    return [
      _block(
        id: 'b-1',
        title: 'Christmas Day closure',
        reason: '[Holiday] Public holiday',
        start: DateTime(now.year, now.month, now.day),
        end: DateTime(now.year, now.month, now.day, 23, 59),
        isFullDay: true,
      ),
      _block(
        id: 'b-2',
        title: 'Electrical rewiring',
        reason: '[Maintenance] Lighting upgrade',
        start: DateTime(now.year, now.month, now.day, 13, 0),
        end: DateTime(now.year, now.month, now.day, 17, 0),
      ),
    ];
  }

  @override
  Future<List<ScheduleBlock>> fetchScheduleBlocks({
    String? from,
    String? to,
    String? stylistId,
  }) async {
    if (pendingFetch != null) return pendingFetch!.future;
    if (errorToThrow != null) throw errorToThrow!;
    return blocks;
  }

  @override
  Future<ScheduleBlock> createScheduleBlock({
    String? stylistId,
    required String title,
    String? reason,
    required DateTime startTime,
    required DateTime endTime,
    bool isFullDay = false,
  }) async {
    createCalls++;
    lastCreatedTitle = title;
    lastCreatedReason = reason;
    lastCreatedFullDay = isFullDay;
    final created = ScheduleBlock(
      blockId: 'new-${blocks.length + 1}',
      salonId: 'salon-1',
      title: title,
      reason: reason,
      startTime: startTime,
      endTime: endTime,
      isFullDay: isFullDay,
    );
    blocks = [...blocks, created];
    return created;
  }

  @override
  Future<void> removeScheduleBlock(String blockId) async {
    removeCalls++;
    blocks = blocks.where((b) => b.blockId != blockId).toList();
  }
}

Future<void> _pumpSchedule(
  WidgetTester tester,
  _FakeSalonScheduleRepository repo, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(430, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [salonScheduleRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: '/admin/schedule-blocks'),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

void main() {
  testWidgets('Shows loading then renders schedule block cards', (tester) async {
    final completer = Completer<List<ScheduleBlock>>();
    final repo = _FakeSalonScheduleRepository()..pendingFetch = completer;

    await _pumpSchedule(tester, repo, settle: false);
    expect(find.byType(AdminBlockScheduleScreen), findsOneWidget);

    completer.complete(_FakeSalonScheduleRepository._defaultBlocks());
    await tester.pumpAndSettle();

    expect(find.byType(ScheduleBlockCard), findsNWidgets(2));
    expect(find.text('Christmas Day closure'), findsOneWidget);
    expect(find.text('Electrical rewiring'), findsOneWidget);
  });

  testWidgets('Type filter narrows list to selected type', (tester) async {
    final repo = _FakeSalonScheduleRepository();
    await _pumpSchedule(tester, repo);

    await tester.tap(find.byKey(const Key('schedule_type_chip_Holiday')));
    await tester.pumpAndSettle();

    expect(find.text('Christmas Day closure'), findsOneWidget);
    expect(find.text('Electrical rewiring'), findsNothing);
  });

  testWidgets('Unblock removes schedule block after confirmation',
      (tester) async {
    final repo = _FakeSalonScheduleRepository();
    await _pumpSchedule(tester, repo);

    await tester.tap(find.byKey(const Key('schedule_unblock_b-2')));
    await tester.pumpAndSettle();

    // Confirm the dialog.
    await tester.tap(find.text('Unblock').last);
    await tester.pumpAndSettle();

    expect(repo.removeCalls, 1);
    expect(find.text('Electrical rewiring'), findsNothing);
  });

  testWidgets('Creates a full-day schedule block through the form',
      (tester) async {
    final repo = _FakeSalonScheduleRepository();
    await _pumpSchedule(tester, repo);

    await tester.tap(find.byKey(const Key('admin_schedule_add_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('schedule_form_type_Holiday')));
    await tester.enterText(
      find.byKey(const Key('schedule_title_field')),
      'Christmas Day closure',
    );
    await tester.enterText(
      find.byKey(const Key('schedule_reason_field')),
      'Public holiday',
    );
    await tester.tap(find.byKey(const Key('schedule_submit_button')));
    await tester.pumpAndSettle();

    expect(repo.createCalls, 1);
    expect(repo.lastCreatedTitle, 'Christmas Day closure');
    expect(repo.lastCreatedReason, '[Holiday] Public holiday');
    expect(repo.lastCreatedFullDay, isTrue);
  });

  testWidgets('Error state shows Retry and reloads', (tester) async {
    final repo = _FakeSalonScheduleRepository()
      ..errorToThrow = const ScheduleException(
        ScheduleFailureType.network,
        "Can't reach the server.",
      );
    await _pumpSchedule(tester, repo);

    expect(find.text('Unable to load schedule blocks'), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(ScheduleBlockCard), findsNWidgets(2));
  });
}