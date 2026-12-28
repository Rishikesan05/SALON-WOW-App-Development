import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/admin_bottom_nav_bar.dart';
import '../application/admin_offers_providers.dart';
import '../data/offer_models.dart';
import 'widgets/admin_offer_widgets.dart';

/// Admin screen to create, edit, activate and deactivate promotional offers.
class AdminOffersManagementScreen extends ConsumerStatefulWidget {
  const AdminOffersManagementScreen({super.key});

  @override
  ConsumerState<AdminOffersManagementScreen> createState() =>
      _AdminOffersManagementScreenState();
}

class _AdminOffersManagementScreenState
    extends ConsumerState<AdminOffersManagementScreen> {
  bool _mutating = false;
  final Set<String> _busyIds = <String>{};

  void _invalidateLists() {
    ref.invalidate(adminOffersListProvider);
    ref.invalidate(adminOffersProvider);
  }

  void _clearFilters() {
    ref.read(adminOfferStatusFilterProvider.notifier).clear();
    ref.read(adminOfferTierFilterProvider.notifier).clear();
  }

  Future<void> _openForm({Offer? offer}) async {
    if (_mutating) return;
    final data = await AdminOfferFormSheet.show(context, initial: offer);
    if (data == null || !mounted) return;

    setState(() => _mutating = true);
    try {
      final repo = ref.read(offersRepositoryProvider);
      if (offer == null) {
        await repo.createOffer(
          stylistId: data.stylistId,
          title: data.title,
          description: data.description,
          cashPrice: data.cashPrice,
          pointsCost: data.pointsCost,
          validUntil: data.validUntil,
          targetTier: data.targetTier,
          status: data.status,
        );
      } else {
        await repo.updateOffer(
          offer.offerId,
          stylistId: data.stylistId,
          title: data.title,
          description: data.description,
          cashPrice: data.cashPrice,
          pointsCost: data.pointsCost,
          validUntil: data.validUntil,
          targetTier: data.targetTier,
          status: data.status,
        );
      }
      _invalidateLists();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(offer == null ? 'Offer created.' : 'Offer updated.'),
        ),
      );
    } on OffersException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save offer.')),
      );
    } finally {
      if (mounted) setState(() => _mutating = false);
    }
  }

  Future<void> _toggleStatus(Offer offer) async {
    if (_mutating || _busyIds.contains(offer.offerId)) return;
    final deactivating = offer.status == OfferStatus.active;

    setState(() => _busyIds.add(offer.offerId));
    try {
      final repo = ref.read(offersRepositoryProvider);
      if (deactivating) {
        await repo.expireOffer(offer.offerId);
      } else {
        await repo.updateOffer(offer.offerId, status: OfferStatus.active);
      }
      _invalidateLists();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deactivating ? 'Offer deactivated.' : 'Offer activated.',
          ),
        ),
      );
    } on OffersException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update offer status.')),
      );
    } finally {
      if (mounted) setState(() => _busyIds.remove(offer.offerId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusFilter = ref.watch(adminOfferStatusFilterProvider);
    final tierFilter = ref.watch(adminOfferTierFilterProvider);
    final offersAsync = ref.watch(adminOffersProvider);
    final hasFilters = statusFilter != null || tierFilter != null;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 3),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Customise Offers', style: AppTextStyles.heading2),
        actions: [
          TextButton.icon(
            key: const Key('admin_offers_add_button'),
            onPressed: _mutating ? null : () => _openForm(),
            icon: const Icon(Icons.add_rounded, color: AppColors.textPrimary),
            label: const Text(
              'Add Offer',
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
                  OfferFilterChips(
                    selectedStatus: statusFilter,
                    onStatusSelected: (value) => ref
                        .read(adminOfferStatusFilterProvider.notifier)
                        .select(value),
                    selectedTier: tierFilter,
                    onTierSelected: (value) => ref
                        .read(adminOfferTierFilterProvider.notifier)
                        .select(value),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: offersAsync.when(
                      loading: () => const OfferListLoading(),
                      error: (error, _) => OfferErrorState(
                        message: error is OffersException
                            ? error.message
                            : 'Unable to load offers.',
                        onRetry: _invalidateLists,
                      ),
                      data: (offers) {
                        if (offers.isEmpty) {
                          return OfferEmptyState(
                            message: hasFilters
                                ? 'No offers match your filters.'
                                : 'No promotional offers or bundles yet.',
                            onClearFilters: hasFilters ? _clearFilters : null,
                            onAdd: () => _openForm(),
                          );
                        }

                        return RefreshIndicator(
                          onRefresh: () async {
                            _invalidateLists();
                            try {
                              await ref.read(adminOffersProvider.future);
                            } catch (_) {}
                          },
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: offers.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final offer = offers[index];
                              return AdminOfferCard(
                                offer: offer,
                                busy: _busyIds.contains(offer.offerId) ||
                                    _mutating,
                                onEdit: () => _openForm(offer: offer),
                                onToggleStatus: () => _toggleStatus(offer),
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