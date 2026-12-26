import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../application/admin_stylists_providers.dart';
import '../data/stylist_models.dart';
import 'widgets/admin_stylist_widgets.dart';

/// Admin screen to add, edit, and toggle stylist availability.
class AdminStylistManagementScreen extends ConsumerStatefulWidget {
  const AdminStylistManagementScreen({super.key});

  @override
  ConsumerState<AdminStylistManagementScreen> createState() =>
      _AdminStylistManagementScreenState();
}

class _AdminStylistManagementScreenState
    extends ConsumerState<AdminStylistManagementScreen> {
  bool _mutating = false;
  final Set<String> _busyIds = <String>{};

  void _invalidateLists() {
    ref.invalidate(adminStylistsListProvider);
    ref.invalidate(adminStylistsProvider);
  }

  void _clearFilters() {
    ref.read(adminStylistStatusFilterProvider.notifier).clear();
    ref.read(adminStylistGenderFilterProvider.notifier).clear();
  }

  Future<void> _openForm({StylistProfile? stylist}) async {
    if (_mutating) return;
    final data = await StylistFormSheet.show(context, initial: stylist);
    if (data == null || !mounted) return;

    setState(() => _mutating = true);
    try {
      final repo = ref.read(stylistsRepositoryProvider);
      if (stylist == null) {
        await repo.createStylist(
          name: data.name,
          gender: data.gender,
          title: data.title,
          specialization: data.specialization,
          experienceYears: data.experienceYears,
          status: data.status,
        );
      } else {
        await repo.updateStylist(
          stylist.stylistId,
          name: data.name,
          gender: data.gender,
          title: data.title,
          specialization: data.specialization,
          experienceYears: data.experienceYears,
          status: data.status,
        );
      }
      _invalidateLists();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            stylist == null ? 'Stylist added.' : 'Stylist updated.',
          ),
        ),
      );
    } on StylistsException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save stylist.')),
      );
    } finally {
      if (mounted) setState(() => _mutating = false);
    }
  }

  Future<void> _toggleStatus(StylistProfile stylist) async {
    if (_mutating || _busyIds.contains(stylist.stylistId)) return;
    final nextStatus = stylist.status == StylistStatus.active
        ? StylistStatus.inactive
        : StylistStatus.active;

    setState(() => _busyIds.add(stylist.stylistId));
    try {
      await ref.read(stylistsRepositoryProvider).updateStylist(
            stylist.stylistId,
            status: nextStatus,
          );
      _invalidateLists();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextStatus == StylistStatus.active
                ? 'Stylist activated.'
                : 'Stylist marked On Leave.',
          ),
        ),
      );
    } on StylistsException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update stylist status.')),
      );
    } finally {
      if (mounted) setState(() => _busyIds.remove(stylist.stylistId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusFilter = ref.watch(adminStylistStatusFilterProvider);
    final genderFilter = ref.watch(adminStylistGenderFilterProvider);
    final stylistsAsync = ref.watch(adminStylistsProvider);
    final hasFilters = statusFilter != null || genderFilter != null;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Stylist Management', style: AppTextStyles.heading2),
        actions: [
          TextButton.icon(
            key: const Key('admin_stylists_add_button'),
            onPressed: _mutating ? null : () => _openForm(),
            icon: const Icon(Icons.add_rounded, color: AppColors.textPrimary),
            label: const Text(
              'Add New Stylist',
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
                  StylistFilterChips(
                    selectedStatus: statusFilter,
                    onStatusSelected: (value) => ref
                        .read(adminStylistStatusFilterProvider.notifier)
                        .select(value),
                    selectedGender: genderFilter,
                    onGenderSelected: (value) => ref
                        .read(adminStylistGenderFilterProvider.notifier)
                        .select(value),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: stylistsAsync.when(
                      loading: () => const StylistListLoading(),
                      error: (error, _) => StylistErrorState(
                        message: error is StylistsException
                            ? error.message
                            : 'Unable to load stylists.',
                        onRetry: _invalidateLists,
                      ),
                      data: (stylists) {
                        if (stylists.isEmpty) {
                          return StylistEmptyState(
                            message: hasFilters
                                ? 'No stylists match your filters.'
                                : 'No stylists added yet.',
                            onClearFilters: hasFilters ? _clearFilters : null,
                            onAdd: () => _openForm(),
                          );
                        }

                        return RefreshIndicator(
                          onRefresh: () async {
                            _invalidateLists();
                            try {
                              await ref.read(adminStylistsProvider.future);
                            } catch (_) {}
                          },
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: stylists.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final stylist = stylists[index];
                              return AdminStylistCard(
                                stylist: stylist,
                                busy: _busyIds.contains(stylist.stylistId) ||
                                    _mutating,
                                onEdit: () => _openForm(stylist: stylist),
                                onToggleStatus: () => _toggleStatus(stylist),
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