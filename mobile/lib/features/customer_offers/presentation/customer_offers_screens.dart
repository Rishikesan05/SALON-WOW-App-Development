import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../application/customer_offers_providers.dart';
import '../data/customer_offer_models.dart';

class CustomerOffersScreen extends ConsumerWidget {
  const CustomerOffersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offers = ref.watch(customerOffersProvider);
    final tier = ref.watch(customerOfferTierProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Offers',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.canvas,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(customerOffersProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              key: const Key('customer_offers_search'),
              onChanged: (value) =>
                  ref.read(customerOfferSearchProvider.notifier).state = value,
              decoration: const InputDecoration(
                hintText: 'Search offers',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: OfferTier.values.map((item) {
                  final selected = item == tier;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item.label),
                      selected: selected,
                      onSelected: (_) => ref
                          .read(customerOfferTierProvider.notifier)
                          .state = item,
                    ),
                  );
                }).toList(),
              ),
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
                  ? const _EmptyState(
                      icon: Icons.local_offer_outlined,
                      title: 'No offers yet',
                      message: 'New Salon WOW offers will appear here.',
                    )
                  : Column(
                      children: [
                        for (final offer in items)
                          _OfferCard(
                            offer: offer,
                            onTap: () =>
                                context.push('/customer/offers/${offer.id}',
                                    extra: offer),
                          ),
                      ],
                    ),
            ),
          ],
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
      appBar: AppBar(
        title: const Text('Offer details'),
        backgroundColor: AppColors.canvas,
      ),
      body: detail.when(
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
          return ListView(
            padding: const EdgeInsets.all(20),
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
                    Text(
                      selected.title,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${selected.discountPercent}% OFF',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                selected.description,
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              Text('Choose payment',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 8),
              ListTile(
                tileColor: AppColors.cardBackground,
                title: Text('Pay LKR ${selected.cashPrice.toStringAsFixed(0)}'),
                leading: const Icon(Icons.payments_outlined),
              ),
              const SizedBox(height: 8),
              ListTile(
                tileColor: AppColors.cardBackground,
                title: Text('Use ${selected.wowPoints} WOW Points'),
                leading: const Icon(Icons.stars_outlined),
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('customer_offer_book_button'),
                onPressed: () => context.push('/services'),
                child: const Text('Book this offer'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final CustomerOffer offer;
  final VoidCallback onTap;

  const _OfferCard({required this.offer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        key: Key('customer_offer_${offer.id}'),
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          offer.title,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '${offer.serviceName} · ${offer.discountPercent}% off',
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${offer.wowPoints}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const Text('WOW'),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(icon, size: 52, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
