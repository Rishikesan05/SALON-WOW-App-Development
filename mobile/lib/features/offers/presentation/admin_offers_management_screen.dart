import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/admin_bottom_nav_bar.dart';
import '../application/admin_offers_providers.dart';
import '../data/offer_models.dart';
import 'widgets/admin_offer_widgets.dart';

/// Admin screen to create, edit, activate and deactivate promotional offers.
/// Matches Figma `10 Admin Offers.png`.
class AdminOffersManagementScreen extends ConsumerStatefulWidget {
  const AdminOffersManagementScreen({super.key});

  @override
  ConsumerState<AdminOffersManagementScreen> createState() =>
      _AdminOffersManagementScreenState();
}

class _AdminOffersManagementScreenState
    extends ConsumerState<AdminOffersManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _mutating = false;
  final Set<String> _busyIds = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _invalidateLists() {
    ref.invalidate(adminOffersListProvider);
    ref.invalidate(adminOffersProvider);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {});
    ref.read(adminOfferStatusFilterProvider.notifier).clear();
    ref.read(adminOfferTierFilterProvider.notifier).clear();
  }

  Future<void> _openTierFilterSheet() async {
    final currentTier = ref.read(adminOfferTierFilterProvider);
    final tiers = <OfferTargetTier?>[null, ...OfferTargetTier.values];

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
                  'Filter by Customer Tier',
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
                  children: tiers.map((tier) {
                    final label = tier?.label ?? 'All Tiers';
                    final selected = currentTier == tier;
                    return Material(
                      color: selected
                          ? AppColors.pureBlack
                          : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        key: Key('offer_tier_chip_$label'),
                        onTap: () {
                          ref
                              .read(adminOfferTierFilterProvider.notifier)
                              .select(tier);
                          Navigator.of(sheetContext).pop();
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? AppColors.pureBlack
                                  : const Color(0xFFECEAE4),
                            ),
                          ),
                          child: Text(
                            label,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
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

  List<Offer> _applySearch(List<Offer> offers) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return offers;
    return offers.where((offer) {
      final titleMatch = offer.title.toLowerCase().contains(query);
      final descMatch =
          offer.description?.toLowerCase().contains(query) ?? false;
      final tierMatch = offer.targetTier.label.toLowerCase().contains(query);
      final stylistMatch =
          offer.stylist?.name.toLowerCase().contains(query) ?? false;
      return titleMatch || descMatch || tierMatch || stylistMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final statusFilter = ref.watch(adminOfferStatusFilterProvider);
    final tierFilter = ref.watch(adminOfferTierFilterProvider);
    final offersAsync = ref.watch(adminOffersProvider);
    final searchQuery = _searchController.text.trim();
    final hasFilters =
        statusFilter != null || tierFilter != null || searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 3),
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        title: Text(
          'Customise Offers',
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
                          key: const Key('admin_offers_search_field'),
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search offers or promo tags...',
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
                                    key: const Key('admin_offers_clear_search'),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppColors.neutralSubtext,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                  ),
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Material(
                                    color: tierFilter != null
                                        ? AppColors.pureBlack
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(9),
                                    child: InkWell(
                                      key: const Key(
                                          'admin_offers_tier_filter_button'),
                                      onTap: _openTierFilterSheet,
                                      borderRadius: BorderRadius.circular(9),
                                      child: SizedBox(
                                        width: 34,
                                        height: 34,
                                        child: Icon(
                                          Icons.tune_rounded,
                                          size: 18,
                                          color: tierFilter != null
                                              ? Colors.white
                                              : const Color(0xFF8C8C8C),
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
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: OfferFilterChips(
                          selectedStatus: statusFilter,
                          onStatusSelected: (value) => ref
                              .read(adminOfferStatusFilterProvider.notifier)
                              .select(value),
                          selectedTier: tierFilter,
                          onTierSelected: (value) => ref
                              .read(adminOfferTierFilterProvider.notifier)
                              .select(value),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: offersAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: OfferListLoading(),
                        ),
                        error: (error, _) => OfferErrorState(
                          message: error is OffersException
                              ? error.message
                              : 'Unable to load offers.',
                          onRetry: _invalidateLists,
                        ),
                        data: (allOffers) {
                          final offers = _applySearch(allOffers);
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
                            color: AppColors.primary,
                            onRefresh: () async {
                              _invalidateLists();
                              try {
                                await ref.read(adminOffersProvider.future);
                              } catch (_) {}
                            },
                            child: ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(16, 2, 16, 88),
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
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 12,
                  child: Material(
                    color: AppColors.pureBlack,
                    borderRadius: BorderRadius.circular(25),
                    elevation: 6,
                    shadowColor: Colors.black.withValues(alpha: 0.25),
                    child: InkWell(
                      key: const Key('admin_offers_add_button'),
                      onTap: _mutating ? null : () => _openForm(),
                      borderRadius: BorderRadius.circular(25),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Add Offer',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
