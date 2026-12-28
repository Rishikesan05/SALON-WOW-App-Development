import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/customer_bottom_nav_bar.dart';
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
      bottomNavigationBar: const CustomerBottomNavBar(currentIndex: 2),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'OFFERS',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: AppColors.textPrimary,
          ),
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  Text(
                    'Offers & Packages',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Exclusive rituals, discounts, and member rewards',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: AppColors.neutralSubtext,
                    ),
                  ),
                  const SizedBox(height: 14),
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
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
      children: [
        // Figma `26 Offer Details.png` Hero Photo with Amber Badge
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 210,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  AppImages.forOffer(selected.title),
                  fit: BoxFit.cover,
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      selected.discountPercent > 0
                          ? '${selected.discountPercent.toStringAsFixed(0)}% OFF'
                          : '${selected.wowPoints} WOW PTS',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          selected.title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        if (selected.description.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            selected.description,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              color: AppColors.neutralSubtext,
              height: 1.45,
            ),
          ),
        ],
        const SizedBox(height: 16),

        // Total Offer Price white card (Figma Exact)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFECEAE4)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Offer Price',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'LKR ${selected.cashPrice.toStringAsFixed(0)}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (savings > 0) ...[
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              'LKR ${original.toStringAsFixed(0)}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppColors.textLight,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCEFD3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  savings > 0
                      ? 'Save LKR ${savings.toStringAsFixed(0)}'
                      : '${selected.wowPoints} WOW pts',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.goldMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        Text(
          'Offer Summary',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFECEAE4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Valid Until',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatOfferValidUntil(selected.validUntil),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFECEAE4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assigned Stylist',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selected.stylist?.name.isNotEmpty == true
                          ? selected.stylist!.name
                          : 'Salon WOW Team',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Included Services',
          body: selected.serviceName.isEmpty
              ? 'This offer applies to any eligible salon service.'
              : selected.serviceName,
        ),
        const _Section(
          title: 'Terms & Conditions',
          body:
              'Applicable for eligible bookings during the offer window.\nFree cancellation up to 4 hours before your appointment.',
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('customer_offer_book_button'),
          onPressed: () => context.push('/services'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Book with Offer',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_rounded, size: 18),
            ],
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