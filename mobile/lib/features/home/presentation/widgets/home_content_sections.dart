import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../booking/data/booking_models.dart';
import '../../../customer_offers/data/customer_offer_models.dart';
import '../../../services/data/service_models.dart';

/// Section heading with optional trailing action (e.g. "See all").
class HomeSectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final bool dot;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
    this.dot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (dot)
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
      ],
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );

/// Next confirmed/pending booking (live from API when signed in, fallback otherwise).
class UpcomingAppointmentCard extends StatelessWidget {
  final VoidCallback onViewDetails;
  final CustomerAppointment? appointment;

  const UpcomingAppointmentCard({
    super.key,
    required this.onViewDetails,
    this.appointment,
  });

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'SW';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final title = appointment?.serviceName ?? 'Classic Haircut & Styling';
    final statusLabel = appointment?.status.label ?? 'Confirmed';
    final timeLabel = appointment != null
        ? '${appointment!.formattedDate} • ${appointment!.formattedTime}'
        : 'Tomorrow, 25 Sep • 10:30 AM';
    final stylistTitle = appointment?.stylistTitle.isNotEmpty == true
        ? appointment!.stylistTitle
        : 'Master Stylist';
    final stylistName = appointment?.stylistName.isNotEmpty == true
        ? appointment!.stylistName
        : 'Kavinda M.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCEFD3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.schedule_rounded,
                  size: 16, color: AppColors.goldMuted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  timeLabel,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.divider,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _initials(stylistName),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stylistTitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppColors.neutralSubtext,
                        ),
                      ),
                      Text(
                        stylistName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onViewDetails,
                  child: Row(
                    children: [
                      Text(
                        'View Details',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceSample {
  final String name;
  final String duration;
  final String price;
  final IconData icon;

  const _ServiceSample(this.name, this.duration, this.price, this.icon);
}

const List<_ServiceSample> _popularServices = [
  _ServiceSample('Precision Haircut', '30 min', 'LKR 2,000', Icons.content_cut_rounded),
  _ServiceSample('Hair Styling', '45 min', 'LKR 2,500', Icons.auto_awesome_rounded),
  _ServiceSample('Beard Trim', '20 min', 'LKR 1,200', Icons.face_6_rounded),
];

/// Horizontally scrolling popular service cards (live API when available, fallback otherwise).
class PopularServicesList extends StatelessWidget {
  final VoidCallback onAdd;
  final List<SalonService>? services;
  final ValueChanged<SalonService>? onSelectService;

  const PopularServicesList({
    super.key,
    required this.onAdd,
    this.services,
    this.onSelectService,
  });

  IconData _iconForCategory(ServiceCategory category) {
    switch (category) {
      case ServiceCategory.men:
        return Icons.face_6_rounded;
      case ServiceCategory.women:
        return Icons.auto_awesome_rounded;
      case ServiceCategory.kids:
        return Icons.child_care_rounded;
      case ServiceCategory.unisex:
        return Icons.content_cut_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final live = services;
    final useLive = live != null && live.isNotEmpty;
    final count = useLive ? (live.length > 6 ? 6 : live.length) : _popularServices.length;

    return SizedBox(
      height: 218,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final String name;
          final String duration;
          final String price;
          final String imageAsset;
          final VoidCallback tapHandler;

          if (useLive) {
            final svc = live[i];
            name = svc.name;
            duration = '${svc.durationMinutes} min';
            price = 'LKR ${svc.price.toStringAsFixed(0)}';
            imageAsset = AppImages.forService(
              name: svc.name,
              category: svc.category.name,
            );
            tapHandler = onSelectService != null
                ? () => onSelectService!(svc)
                : onAdd;
          } else {
            final s = _popularServices[i];
            name = s.name;
            duration = s.duration;
            price = s.price;
            imageAsset = AppImages.forService(name: s.name);
            tapHandler = onAdd;
          }

          return Container(
            width: 170,
            padding: const EdgeInsets.all(10),
            decoration: _cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    imageAsset,
                    height: 82,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined,
                        size: 12, color: AppColors.neutralSubtext),
                    const SizedBox(width: 4),
                    Text(
                      duration,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        price,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: tapHandler,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Featured promotion card (live first offer when signed in, fallback otherwise).
class SpecialOfferCard extends StatelessWidget {
  final VoidCallback onClaim;
  final CustomerOffer? offer;

  const SpecialOfferCard({
    super.key,
    required this.onClaim,
    this.offer,
  });

  @override
  Widget build(BuildContext context) {
    final badge = offer != null
        ? (offer!.discountPercent > 0
            ? '${offer!.discountPercent.toStringAsFixed(0)}% OFF OFFER'
            : '${offer!.wowPoints} WOW POINTS')
        : '15% OFF MIDWEEK';
    final title = offer?.title ?? 'Midweek Styling Ritual';
    final desc = offer?.description.isNotEmpty == true
        ? offer!.description
        : 'Book any cut & treatment package on Wednesdays for a curated signature refresh.';
    final validLabel = offer != null
        ? formatOfferValidUntil(offer!.validUntil)
        : 'Valid until Oct 15';
    final imgAsset = offer != null
        ? AppImages.forOffer(offer!.title)
        : AppImages.spaTreatment;
    final tagShort = offer != null
        ? (offer!.discountPercent > 0
            ? '-${offer!.discountPercent.toStringAsFixed(0)}%'
            : 'LKR ${offer!.cashPrice.toStringAsFixed(0)}')
        : '-15%';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCEFD3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.goldMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  desc,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.neutralSubtext,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      validLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                    GestureDetector(
                      onTap: onClaim,
                      child: Text(
                        'Claim Offer →',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 78,
              height: 92,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    imgAsset,
                    fit: BoxFit.cover,
                  ),
                  Container(color: Colors.black.withValues(alpha: 0.25)),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tagShort,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "About SALON WOW" card with quick actions.
class AboutSalonCard extends StatelessWidget {
  final ValueChanged<String> onAction;

  const AboutSalonCard({super.key, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 162,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    AppImages.salonInterior,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 14, color: AppColors.accent),
                          const SizedBox(width: 4),
                          Text(
                            '4.9 (184 reviews)',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Salon WOW Pambahinna',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 14, color: AppColors.goldMuted),
              const SizedBox(width: 4),
              Text(
                'Pambahinna, Belihuloya',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.neutralSubtext,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              _action(Icons.call_outlined, 'Call'),
              const SizedBox(width: 8),
              _action(Icons.directions_outlined, 'Directions'),
              const SizedBox(width: 8),
              _action(Icons.info_outline_rounded, 'Details'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () => onAction(label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppColors.goldMuted),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
