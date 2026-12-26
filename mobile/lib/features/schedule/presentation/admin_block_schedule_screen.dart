import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../application/admin_schedule_providers.dart';
import '../data/schedule_block_models.dart';
import 'widgets/admin_schedule_widgets.dart';

class AdminBlockScheduleScreen extends ConsumerStatefulWidget {
  const AdminBlockScheduleScreen({super.key});

  @override
  ConsumerState<AdminBlockScheduleScreen> createState() =>
      _AdminBlockScheduleScreenState();
}

class _AdminBlockScheduleScreenState
    extends ConsumerState<AdminBlockScheduleScreen> {
  bool _mutating = false;
  final Set<String> _busyIds = <String>{};

  void _invalidate() {
    ref.invalidate(adminScheduleBlocksProvider);
  }

  Future<void> _openForm() async {
    if (_mutating) return;
    final data = await ScheduleBlockFormSheet.show(context);
    if (data == null || !mounted) return;

    setState(() => _mutating = true);
    try {
      await ref.read(salonScheduleRepositoryProvider).createScheduleBlock(
            title: data.title,
            reason: data.note,
            startTime: data.startTime,
            endTime: data.endTime,
            isFullDay: data.isFullDay,
          );
      _invalidate();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule block created.')),
      );
    } on ScheduleException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to create schedule block.')),
      );
    } finally {
      if (mounted) setState(() => _mutating = false);
    }
  }

  Future<void> _unblock(ScheduleBlock block) async {
    if (_mutating || _busyIds.contains(block.blockId)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Unblock schedule?'),
        content: Text(
          'Remove "${block.title}" from ${formatScheduleRange(block)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Unblock'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busyIds.add(block.blockId));
    try {
      await ref
          .read(salonScheduleRepositoryProvider)
          .removeScheduleBlock(block.blockId);
      _invalidate();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule block removed.')),
      );
    } on ScheduleException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to remove schedule block.')),
      );
    } finally {
      if (mounted) setState(() => _busyIds.remove(block.blockId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeFilter = ref.watch(adminScheduleTypeFilterProvider);
    final blocksAsync = ref.watch(adminScheduleBlocksProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Block Schedule', style: AppTextStyles.heading2),
        actions: [
          TextButton.icon(
            key: const Key('admin_schedule_add_button'),
            onPressed: _mutating ? null : _openForm,
            icon: const Icon(Icons.add_rounded, color: AppColors.textPrimary),
            label: const Text(
              'Block New',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  ScheduleTypeChips(
                    selected: typeFilter,
                    onSelected: (value) => ref
                        .read(adminScheduleTypeFilterProvider.notifier)
                        .select(value),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: blocksAsync.when(
                      loading: () => const ScheduleListLoading(),
                      error: (error, _) => ScheduleErrorState(
                        message: error is ScheduleException
                            ? error.message
                            : 'Unable to load schedule blocks.',
                        onRetry: _invalidate,
                      ),
                      data: (blocks) {
                        final filtered = typeFilter == null
                            ? blocks
                            : blocks.where((b) => b.type == typeFilter).toList();

                        if (filtered.isEmpty) {
                          return ScheduleEmptyState(
                            message: typeFilter == null
                                ? 'No blocks scheduled yet.'
                                : 'No ${typeFilter.label.toLowerCase()} blocks found.',
                            onAdd: _openForm,
                            onClearFilters: typeFilter == null
                                ? null
                                : () => ref
                                    .read(
                                      adminScheduleTypeFilterProvider.notifier,
                                    )
                                    .clear(),
                          );
                        }

                        return RefreshIndicator(
                          onRefresh: () async {
                            _invalidate();
                            try {
                              await ref.read(adminScheduleBlocksProvider.future);
                            } catch (_) {}
                          },
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final block = filtered[index];
                              return ScheduleBlockCard(
                                block: block,
                                busy: _busyIds.contains(block.blockId) ||
                                    _mutating,
                                onUnblock: () => _unblock(block),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}