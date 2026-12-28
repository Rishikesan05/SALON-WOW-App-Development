import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/admin_bottom_nav_bar.dart';
import '../application/admin_services_providers.dart';
import '../application/services_providers.dart';
import '../data/service_models.dart';
import 'widgets/admin_service_widgets.dart';
import 'widgets/services_widgets.dart';

/// Admin screen to create, edit, activate/deactivate salon services.
class AdminServicesManagementScreen extends ConsumerStatefulWidget {
  const AdminServicesManagementScreen({super.key});

  @override
  ConsumerState<AdminServicesManagementScreen> createState() =>
      _AdminServicesManagementScreenState();
}

class _AdminServicesManagementScreenState
    extends ConsumerState<AdminServicesManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _mutating = false;
  final Set<String> _busyIds = <String>{};

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(adminServiceSearchQueryProvider);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      ref.read(adminServiceSearchQueryProvider.notifier).setQuery(value.trim());
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    ref.read(adminServiceSearchQueryProvider.notifier).clear();
  }

  void _clearFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    ref.read(adminServiceSearchQueryProvider.notifier).clear();
    ref.read(adminServiceCategoryFilterProvider.notifier).clear();
    ref.read(adminServiceStatusFilterProvider.notifier).clear();
  }

  void _invalidateLists() {
    ref.invalidate(adminServicesListProvider);
    ref.invalidate(adminServicesProvider);
    ref.invalidate(customerServicesProvider);
    ref.invalidate(servicesListProvider);
  }

  Future<void> _openForm({SalonService? service}) async {
    if (_mutating) return;
    final data = await AdminServiceFormSheet.show(context, initial: service);
    if (data == null || !mounted) return;

    setState(() => _mutating = true);
    try {
      final repo = ref.read(servicesRepositoryProvider);
      if (service == null) {
        await repo.createService(
          stylistId: data.stylistId,
          category: data.category,
          name: data.name,
          description: data.description,
          price: data.price,
          durationMinutes: data.durationMinutes,
          pointsReward: data.pointsReward,
          isActive: data.isActive,
        );
      } else {
        await repo.updateService(
          service.serviceId,
          stylistId: data.stylistId,
          category: data.category,
          name: data.name,
          description: data.description,
          price: data.price,
          durationMinutes: data.durationMinutes,
          pointsReward: data.pointsReward,
          isActive: data.isActive,
        );
      }
      _invalidateLists();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(service == null ? 'Service created.' : 'Service updated.'),
        ),
      );
    } on ServicesException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save service. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _mutating = false);
    }
  }

  Future<void> _toggleActive(SalonService service) async {
    if (_mutating || _busyIds.contains(service.serviceId)) return;
    setState(() => _busyIds.add(service.serviceId));
    try {
      final repo = ref.read(servicesRepositoryProvider);
      if (service.isActive) {
        await repo.deactivateService(service.serviceId);
      } else {
        await repo.updateService(service.serviceId, isActive: true);
      }
      _invalidateLists();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            service.isActive
                ? 'Service deactivated.'
                : 'Service activated.',
          ),
        ),
      );
    } on ServicesException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update service status.')),
      );
    } finally {
      if (mounted) setState(() => _busyIds.remove(service.serviceId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = ref.watch(adminServiceCategoryFilterProvider);
    final status = ref.watch(adminServiceStatusFilterProvider);
    final servicesAsync = ref.watch(adminServicesProvider);
    final hasFilters = category != null ||
        status != null ||
        _searchController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 2),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Customise Services', style: AppTextStyles.heading2),
        actions: [
          TextButton.icon(
            onPressed: _mutating ? null : () => _openForm(),
            icon: const Icon(Icons.add_rounded, color: AppColors.textPrimary),
            label: const Text(
              'Add Service',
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
                  TextField(
                    key: const Key('admin_services_search_field'),
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search services, treatments...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              key: const Key('admin_services_clear_search'),
                              icon: const Icon(Icons.close_rounded),
                              onPressed: _clearSearch,
                            ),
                      filled: true,
                      fillColor: AppColors.cardBackground,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ServiceCategoryChips(
                    selected: category,
                    onSelected: (value) => ref
                        .read(adminServiceCategoryFilterProvider.notifier)
                        .select(value),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _StatusChip(
                        key: const Key('admin_status_all'),
                        label: 'All',
                        selected: status == null,
                        onTap: () => ref
                            .read(adminServiceStatusFilterProvider.notifier)
                            .select(null),
                      ),
                      const SizedBox(width: 8),
                      _StatusChip(
                        key: const Key('admin_status_active'),
                        label: 'Active',
                        selected: status == true,
                        onTap: () => ref
                            .read(adminServiceStatusFilterProvider.notifier)
                            .select(true),
                      ),
                      const SizedBox(width: 8),
                      _StatusChip(
                        key: const Key('admin_status_inactive'),
                        label: 'Inactive',
                        selected: status == false,
                        onTap: () => ref
                            .read(adminServiceStatusFilterProvider.notifier)
                            .select(false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: servicesAsync.when(
                      loading: () => const ServiceListLoading(),
                      error: (error, _) => ServiceErrorState(
                        message: error is ServicesException
                            ? error.message
                            : 'Unable to load services.',
                        onRetry: _invalidateLists,
                      ),
                      data: (services) {
                        if (services.isEmpty) {
                          return AdminServiceEmptyState(
                            message: hasFilters
                                ? 'No services match your filters.'
                                : 'No services have been added yet.',
                            onClearFilters: hasFilters ? _clearFilters : null,
                            onAdd: () => _openForm(),
                          );
                        }
                        return RefreshIndicator(
                          onRefresh: () async {
                            _invalidateLists();
                            try {
                              await ref.read(adminServicesProvider.future);
                            } catch (_) {}
                          },
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: services.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final service = services[index];
                              return AdminServiceCard(
                                service: service,
                                busy: _busyIds.contains(service.serviceId) ||
                                    _mutating,
                                onEdit: () => _openForm(service: service),
                                onToggleActive: () => _toggleActive(service),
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

class _StatusChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.caption.copyWith(
              fontSize: 12,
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