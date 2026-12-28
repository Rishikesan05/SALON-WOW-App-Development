import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Shared 5-tab floating bottom navigation bar matching Figma Admin NavBar
/// (`01 Admin Home`, `06 Schedule`, `07 Services`, `10 Offers`, `13 Profile`).
class AdminBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const AdminBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  static const _items = <({IconData icon, String label, String route})>[
    (icon: Icons.home_rounded, label: 'Home', route: '/admin/home'),
    (
      icon: Icons.calendar_month_rounded,
      label: 'Schedule',
      route: '/admin/appointments',
    ),
    (
      icon: Icons.content_cut_rounded,
      label: 'Services',
      route: '/admin/services',
    ),
    (
      icon: Icons.local_offer_outlined,
      label: 'Offers',
      route: '/admin/offers',
    ),
    (
      icon: Icons.person_outline_rounded,
      label: 'Profile',
      route: '/admin/profile',
    ),
  ];

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;
    context.go(_items[index].route);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.divider),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(_items.length, (i) {
                  final item = _items[i];
                  final active = i == currentIndex;
                  return Expanded(
                    child: InkWell(
                      key: Key('admin_nav_${item.label.toLowerCase()}'),
                      onTap: () => _onTap(context, i),
                      borderRadius: BorderRadius.circular(18),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        decoration: BoxDecoration(
                          color:
                              active ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item.icon,
                              size: 20,
                              color: active
                                  ? AppColors.accent
                                  : AppColors.neutralSubtext,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w500,
                                color: active
                                    ? Colors.white
                                    : AppColors.neutralSubtext,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
