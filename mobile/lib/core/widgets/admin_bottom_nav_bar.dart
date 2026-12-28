import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Floating pill 5-tab Admin bottom navigation matching Figma Admin NavBar
/// (`01 Admin Home`, `06 Schedule`, `07 Services`, `10 Offers`, `13 Profile`).
class AdminBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const AdminBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  static const _items = <({IconData icon, String label, String route})>[
    (icon: Icons.home_outlined, label: 'Home', route: '/admin/home'),
    (
      icon: Icons.calendar_today_outlined,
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
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Container(
              height: 74,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(38),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(_items.length, (i) {
                  final item = _items[i];
                  final active = i == currentIndex;
                  return Expanded(
                    child: GestureDetector(
                      key: Key('admin_nav_${item.label.toLowerCase()}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _onTap(context, i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: active ? 40 : 28,
                            height: active ? 40 : 28,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              item.icon,
                              size: 20,
                              color:
                                  active ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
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
        ),
      ),
    );
  }
}
