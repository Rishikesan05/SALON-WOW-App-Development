import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../application/customer_offers_providers.dart';
import '../data/customer_offer_models.dart';
import 'widgets/offer_card.dart';
import 'widgets/offer_category_chips.dart';

class CustomerOffersScreen extends ConsumerWidget {
  const CustomerOffersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offers = ref.watch(filteredCustomerOffersProvider);
    final category = ref.watch(customerOfferCategoryFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Offers & Packages',
          style: AppTextStyles.heading2,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: RefreshIndicator(
              onRefresh: () async => ref.refresh(customerOffersProvider),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    key: const Key('customer_offers_search'),
                    onChanged: (value) => ref
                        .read(customerOfferSearchProvider.notifier)
                        .state = value,
                    decoration: InputDecoration(
                      hintText: 'Search offers or promo tags...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: AppColors.cardBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OfferCategoryChips(
                    selected: category,
                    onSelected: (value) => ref
                        .read(customerOfferCategoryFilterProvider.notifier)
                        .state = value,
                  ),
                  const SizedBox(height: 16),
                  offers.when(
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (error, _) => _EmptyState(
                      icon: Icons.error_outline,
                      title: 'Unable to load offers',
                      message: error.toString(),
                    ),
                    data: (items) => items.isEmpty
                        ? _EmptyState(
                            icon: Icons.local_offer_outlined,
                            title: category == null
                                ? 'No offers yet'
                                : 'No ${category.label.toLowerCase()}',
                            message: category == null
                                ? 'New Salon WOW offers will appear here.'
                                : 'Try another filter or check back soon for new offers.',
                          )
                        : Column(
                            children: [
                              for (final offer in items)
                                OfferCard(
                                  offer: offer,
                                  onTap: () => context.push(
                                    '/customer/offers/${offer.id}',
                                    extra: offer,
                                  ),
                                  onClaim: () => context.push(
                                    '/customer/offers/${offer.id}',
                                    extra: offer,
                                  ),
                                ),
                            ],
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

class OfferDetailsScreen extends ConsumerWidget {
  final String offerId;
  final CustomerOffer? offer;

  const OfferDetailsScreen({
    super.key,
    required this.offerId,
    this.offer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(customerOfferDetailProvider(offerId));
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Offer Details', style: AppTextStyles.heading2),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: detail.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _EmptyState(
                icon: Icons.error_outline,
                title: 'Unable to load offer',
                message: error.toString(),
              ),
              data: (item) {
                final selected = item ?? offer;
                if (selected == null) {
                  return const _EmptyState(
                    icon: Icons.local_offer_outlined,
                    title: 'Offer unavailable',
                    message: 'This offer could not be found.',
                  );
                }
                return _OfferDetailBody(selected: selected);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _OfferDetailBody extends StatelessWidget {
  final CustomerOffer selected;

  const _OfferDetailBody({required this.selected});

  @override
  Widget build(BuildContext context) {
    final original = selected.originalPrice;
    final savings = selected.savingsAmount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${selected.discountPercent.toStringAsFixed(0)}% OFF',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                selected.title,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (selected.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  selected.description,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (savings > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 8, bottom: 2),
                      child: Text(
                        'LKR ${original.toStringAsFixed(0)}',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white54,
                          fontSize: 13,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  Text(
                    'LKR ${selected.cashPrice.toStringAsFixed(0)}',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              if (savings > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'Save LKR ${savings.toStringAsFixed(0)}',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Included Service',
          body: selected.serviceName.isEmpty
              ? 'This offer applies to any eligible salon service.'
              : selected.serviceName,
        ),
        if (selected.stylist != null &&
            selected.stylist!.name.trim().isNotEmpty)
          _Section(
            title: 'Assigned Stylist',
            body:
                '${selected.stylist!.name}${selected.stylist!.title.isEmpty ? '' : ' · ${selected.stylist!.title}'}',
          ),
        _Section(
          title: 'Valid Until',
          body: formatOfferValidUntil(selected.validUntil),
        ),
        const _Section(
          title: 'Terms & Conditions',
          body:
              'Applicable for eligible bookings during the offer window.\nFree cancellation up to 4 hours before your appointment.',
        ),
        const SizedBox(height: 8),
        const Text('Choose payment', style: AppTextStyles.label),
        const SizedBox(height: 8),
        _PaymentTile(
          icon: Icons.payments_outlined,
          label: 'Pay LKR ${selected.cashPrice.toStringAsFixed(0)}',
        ),
        const SizedBox(height: 8),
        _PaymentTile(
          icon: Icons.stars_outlined,
          label: 'Use ${selected.wowPoints} WOW Points',
        ),
        const SizedBox(height: 20),
        FilledButton(
          key: const Key('customer_offer_book_button'),
          onPressed: () => context.push('/services'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.cardBackground,
            minimumSize: const Size.fromHeight(52),
          ),
          child: const Text(
            'Book with Offer',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.neutralSubtext,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 13,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PaymentTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.goldMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.label.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Icon(icon, size: 52, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}