import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/admin_bottom_nav_bar.dart';
import '../application/admin_services_providers.dart';
import '../application/services_providers.dart';
import '../data/service_models.dart';
import 'widgets/admin_service_widgets.dart';
import 'widgets/services_widgets.dart';

/// Admin screen to create, edit, activate/deactivate salon services.
/// Matches Figma `07 Admin Services.png`.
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

  static const _figmaCategories = <ServiceCategory?>[
    null,
    ServiceCategory.women,
    ServiceCategory.men,
    ServiceCategory.kids,
    ServiceCategory.unisex,
  ];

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

  Future<void> _openStatusFilterSheet() async {
    final currentStatus = ref.read(adminServiceStatusFilterProvider);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Services',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatusFilterPill(
                      key: const Key('admin_status_all'),
                      label: 'All',
                      selected: currentStatus == null,
                      onTap: () {
                        ref
                            .read(adminServiceStatusFilterProvider.notifier)
                            .select(null);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                    _StatusFilterPill(
                      key: const Key('admin_status_active'),
                      label: 'Active',
                      selected: currentStatus == true,
                      onTap: () {
                        ref
                            .read(adminServiceStatusFilterProvider.notifier)
                            .select(true);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                    _StatusFilterPill(
                      key: const Key('admin_status_inactive'),
                      label: 'Inactive',
                      selected: currentStatus == false,
                      onTap: () {
                        ref
                            .read(adminServiceStatusFilterProvider.notifier)
                            .select(false);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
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
          content:
              Text(service == null ? 'Service created.' : 'Service updated.'),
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
        const SnackBar(
            content: Text('Unable to save service. Please try again.')),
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
            service.isActive ? 'Service deactivated.' : 'Service activated.',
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
        backgroundColor: AppColors.cardBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        title: Text(
          'Customise Services',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFF0EFEA),
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFECEAE4)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          key: const Key('admin_services_search_field'),
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search services, treatments, stylists...',
                            hintStyle: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              color: const Color(0xFF767676),
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: AppColors.textPrimary,
                            ),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_searchController.text.isNotEmpty)
                                  IconButton(
                                    key:
                                        const Key('admin_services_clear_search'),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppColors.neutralSubtext,
                                    ),
                                    onPressed: _clearSearch,
                                  ),
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Material(
                                    color: status != null
                                        ? AppColors.pureBlack
                                        : const Color(0xFFF2F1EE),
                                    borderRadius: BorderRadius.circular(9),
                                    child: InkWell(
                                      key: const Key(
                                          'admin_services_filter_button'),
                                      onTap: _openStatusFilterSheet,
                                      borderRadius: BorderRadius.circular(9),
                                      child: SizedBox(
                                        width: 34,
                                        height: 34,
                                        child: Icon(
                                          Icons.tune_rounded,
                                          size: 18,
                                          color: status != null
                                              ? Colors.white
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _figmaCategories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = _figmaCategories[index];
                          final isSelected = category == cat;
                          final label = cat?.label ?? 'All';
                          return Material(
                            color: isSelected
                                ? AppColors.pureBlack
                                : AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              key: Key(
                                  'admin_service_category_${cat?.name ?? 'all'}'),
                              onTap: () => ref
                                  .read(adminServiceCategoryFilterProvider
                                      .notifier)
                                  .select(cat),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.pureBlack
                                        : const Color(0xFFECEAE4),
                                  ),
                                ),
                                child: Text(
                                  label,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: servicesAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: ServiceListLoading(),
                        ),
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
                            color: AppColors.primary,
                            onRefresh: () async {
                              _invalidateLists();
                              try {
                                await ref.read(adminServicesProvider.future);
                              } catch (_) {}
                            },
                            child: ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(16, 2, 16, 88),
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
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: Center(
                    child: Material(
                      color: AppColors.pureBlack,
                      borderRadius: BorderRadius.circular(28),
                      elevation: 6,
                      shadowColor: Colors.black.withValues(alpha: 0.25),
                      child: InkWell(
                        key: const Key('admin_services_add_button'),
                        onTap: _mutating ? null : () => _openForm(),
                        borderRadius: BorderRadius.circular(28),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 13,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.add_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Add Service',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.pureBlack : AppColors.cardBackground,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.pureBlack : const Color(0xFFECEAE4),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
