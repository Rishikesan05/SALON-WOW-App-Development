import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Customer floating pill bottom navigation (Figma: Home, Services, Offers,
/// Bookings, Profile). Active tab = black filled circle with white icon.
class CustomerBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTapOverride;

  const CustomerBottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTapOverride,
  });

  static const items = <({IconData icon, String label, String route})>[
    (icon: Icons.home_outlined, label: 'Home', route: '/home'),
    (icon: Icons.content_cut_rounded, label: 'Services', route: '/services'),
    (icon: Icons.local_offer_outlined, label: 'Offers', route: '/customer/offers'),
    (icon: Icons.calendar_today_outlined, label: 'Bookings', route: '/bookings'),
    (icon: Icons.person_outline_rounded, label: 'Profile', route: '/profile'),
  ];

  void _onTap(BuildContext context, int i) {
    if (onTapOverride != null) {
      onTapOverride!(i);
      return;
    }
    if (i == currentIndex) return;
    context.go(items[i].route);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: List.generate(items.length, (i) {
              final item = items[i];
              final active = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  key: Key('nav_${item.label}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onTap(context, i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: active ? 40 : 28,
                        height: active ? 40 : 28,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.icon,
                          size: 20,
                          color: active ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
