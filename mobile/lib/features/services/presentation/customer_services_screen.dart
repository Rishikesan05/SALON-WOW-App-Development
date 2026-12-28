import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/customer_bottom_nav_bar.dart';
import '../../booking/application/booking_providers.dart';
import '../application/services_providers.dart';
import '../data/service_models.dart';
import 'widgets/service_card.dart';
import 'widgets/service_selection_bar.dart';
import 'widgets/services_widgets.dart';

/// Customer Services catalog screen consuming [customerServicesProvider].
class CustomerServicesScreen extends ConsumerStatefulWidget {
  const CustomerServicesScreen({super.key});

  @override
  ConsumerState<CustomerServicesScreen> createState() =>
      _CustomerServicesScreenState();
}

class _CustomerServicesScreenState
    extends ConsumerState<CustomerServicesScreen> {
  static const Duration _searchDebounceDuration = Duration(milliseconds: 300);

  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(serviceSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    setState(() {});
    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (!mounted) return;
      ref.read(serviceSearchQueryProvider.notifier).setQuery(value);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    ref.read(serviceSearchQueryProvider.notifier).clear();
  }

  void _clearAllFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    ref.read(selectedServiceCategoryProvider.notifier).clear();
    ref.read(serviceSearchQueryProvider.notifier).clear();
  }

  Future<void> _refresh() async {
    final activeQuery = ref.read(activeServiceQueryProvider);
    ref.invalidate(servicesListProvider(activeQuery));
    try {
      await ref.read(servicesListProvider(activeQuery).future);
    } catch (_) {
      // Failure state is surfaced through customerServicesProvider.
    }
  }

  void _retry() {
    final activeQuery = ref.read(activeServiceQueryProvider);
    ref.invalidate(servicesListProvider(activeQuery));
  }

  void _startBooking(SalonService service) {
    ref.read(selectedBookingServiceProvider.notifier).select(service);
    context.push('/booking/select-slot', extra: service);
  }

  void _showServiceDetailsSheet(SalonService service) {
    final description = service.description;
    final stylist = service.stylist;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      service.name,
                      style: AppTextStyles.heading2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      service.category.label,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.goldMuted,
                      ),
                    ),
                  ),
                ],
              ),
              if (description != null) ...[
                const SizedBox(height: 10),
                Text(
                  description,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.neutralSubtext,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 16,
                          color: AppColors.goldMuted,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${service.durationMinutes} min',
                          style: AppTextStyles.label,
                        ),
                        if (service.pointsReward > 0) ...[
                          const Spacer(),
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '+${service.pointsReward} WOW pts',
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.goldMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (stylist != null && stylist.name.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 16,
                            color: AppColors.goldMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              stylist.title.isNotEmpty
                                  ? '${stylist.name} • ${stylist.title}'
                                  : stylist.name,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Price',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.neutralSubtext,
                          ),
                        ),
                        Text(
                          formatLkrPrice(service.price),
                          style: AppTextStyles.heading3.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _startBooking(service);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.cardBackground,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Book this service',
                      style: AppTextStyles.button.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _errorMessage(Object error) {
    if (error is ServicesException) return error.message;
    return 'Something went wrong. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = ref.watch(selectedServiceCategoryProvider);
    final searchQuery = ref.watch(serviceSearchQueryProvider);
    final servicesAsync = ref.watch(customerServicesProvider);
    final selectedService = ref.watch(selectedBookingServiceProvider);
    final hasFilters =
        selectedCategory != null || searchQuery.trim().isNotEmpty;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const CustomerBottomNavBar(currentIndex: 1),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: canPop
            ? IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.textPrimary,
                ),
              )
            : null,
        title: const Text(
          'Services',
          style: AppTextStyles.heading2,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: TextField(
                    key: const Key('services_search_field'),
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    style: AppTextStyles.bodyLarge.copyWith(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Search services...',
                      hintStyle: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textLight,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppColors.neutralSubtext,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              key: const Key('services_clear_search'),
                              onPressed: _clearSearch,
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.neutralSubtext,
                              ),
                            )
                          : null,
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
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ServiceCategoryChips(
                    selected: selectedCategory,
                    onSelected: (category) => ref
                        .read(selectedServiceCategoryProvider.notifier)
                        .select(category),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: servicesAsync.when(
                    loading: () => const SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16, 4, 16, 24),
                      child: ServiceListLoading(),
                    ),
                    error: (error, _) => RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: [
                          ServiceErrorState(
                            message: _errorMessage(error),
                            onRetry: _retry,
                          ),
                        ],
                      ),
                    ),
                    data: (services) {
                      if (services.isEmpty) {
                        return RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _refresh,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            children: [
                              ServiceEmptyState(
                                message: hasFilters
                                    ? 'Try another category or search term.'
                                    : 'No services are available right now.',
                                onClearFilters:
                                    hasFilters ? _clearAllFilters : null,
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: _refresh,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: services.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final service = services[index];
                            final isSelected = selectedService?.serviceId ==
                                service.serviceId;
                            return ServiceCard(
                              service: service,
                              isSelected: isSelected,
                              onTap: () => _showServiceDetailsSheet(service),
                              onAdd: () => ref
                                  .read(selectedBookingServiceProvider.notifier)
                                  .toggle(service),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                if (selectedService != null)
                  ServiceSelectionBar(
                    selectedService: selectedService,
                    onSchedule: () => _startBooking(selectedService),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
