import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/admin_bottom_nav_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../application/admin_profile_providers.dart';
import '../data/admin_profile_models.dart';
import 'admin_salon_settings_screen.dart';
import 'admin_settings_preferences_screen.dart';

/// Figma `13 Admin profile.png` & `18 Logout.png` exact implementation.
class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salonAsync = ref.watch(adminSalonSettingsProvider);
    final salon = salonAsync.valueOrNull ??
        const SalonSettingsModel(
          salonId: '',
          name: 'Salon WOW',
          phone: '+94 77 123 4567',
          address: 'Pambahinna, Belihuloya, Ratnapura',
          city: 'Belihuloya',
          opensAt: '09:00',
          closesAt: '19:00',
        );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 4),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                // Figma Header: ADMIN STUDIO / SALON WOW + Bell + Avatar Circle
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                  color: AppColors.canvas,
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ADMIN STUDIO',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                              color: AppColors.goldMuted,
                            ),
                          ),
                          Text(
                            'SALON WOW',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        key: const Key('admin_profile_notifications_button'),
                        onPressed: () => context.push('/admin/notifications'),
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          size: 24,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                    children: [
                      Center(
                        child: Text(
                          'Profile',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Figma Identity Hero Card with 3 inline editable rows
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        'WOW',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.accent,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: -2,
                                      bottom: -2,
                                      child: Container(
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: AppColors.accent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.verified_rounded,
                                          size: 13,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              salon.name,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            size: 16,
                                            color: AppColors.accent,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        salon.phone,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          color: AppColors.neutralSubtext,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on_outlined,
                                            size: 13,
                                            color: AppColors.goldMuted,
                                          ),
                                          const SizedBox(width: 3),
                                          Expanded(
                                            child: Text(
                                              salon.address,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 12,
                                                color: AppColors.neutralSubtext,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Divider(
                                height: 1,
                                color: Color(0xFFF0EFEA),
                              ),
                            ),
                            _EditableStudioRow(
                              key: const Key(
                                'admin_profile_salon_settings_tile',
                              ),
                              icon: Icons.storefront_outlined,
                              label: 'SALON NAME',
                              value: salon.name,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const AdminSalonSettingsScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            _EditableStudioRow(
                              icon: Icons.call_outlined,
                              label: 'PHONE NUMBER',
                              value: salon.phone,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const AdminSalonSettingsScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            _EditableStudioRow(
                              icon: Icons.location_on_outlined,
                              label: 'ADDRESS',
                              value: salon.address,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const AdminSalonSettingsScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Figma Menu Navigation List Card (Exact 4 rows)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _FigmaMenuRow(
                              key: const Key('admin_profile_stylists_tile'),
                              icon: Icons.groups_outlined,
                              title: 'Stylist Management',
                              subtitle: 'Add, remove & roster stylists',
                              showPencil: true,
                              onTap: () => context.push('/admin/stylists'),
                            ),
                            const Divider(
                              height: 1,
                              indent: 68,
                              color: Color(0xFFF0EFEA),
                            ),
                            _FigmaMenuRow(
                              key: const Key('admin_profile_wow_points_tile'),
                              icon: Icons.local_offer_outlined,
                              title: 'WOW Points System',
                              subtitle: 'Points rate & customer reward tiers',
                              showPencil: true,
                              onTap: () => context.push('/admin/wow-points'),
                            ),
                            const Divider(
                              height: 1,
                              indent: 68,
                              color: Color(0xFFF0EFEA),
                            ),
                            _FigmaMenuRow(
                              key: const Key(
                                'admin_profile_policy_editor_tile',
                              ),
                              icon: Icons.verified_user_outlined,
                              title: 'Customer Privacy & Policy',
                              subtitle:
                                  'Review & update customer data policy',
                              showPencil: true,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const AdminPolicyEditorScreen(),
                                ),
                              ),
                            ),
                            const Divider(
                              height: 1,
                              indent: 68,
                              color: Color(0xFFF0EFEA),
                            ),
                            _FigmaMenuRow(
                              key: const Key(
                                'admin_profile_settings_preferences_tile',
                              ),
                              icon: Icons.tune_rounded,
                              title: 'Settings & Preferences',
                              subtitle: null,
                              showPencil: false,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const AdminSettingsPreferencesScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Figma Log Out Card
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          key: const Key('admin_profile_logout_button'),
                          onTap: () => _confirmLogout(context, ref),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.logout_rounded,
                                  size: 20,
                                  color: AppColors.error,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Log Out',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.error,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  'v2.4.1 (Admin Build)',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Log Out of Admin Studio?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'You will be signed out of Salon WOW Admin and returned to the login screen.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: AppColors.neutralSubtext,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('admin_logout_confirm_button'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ref.read(sessionProvider.notifier).clear();
      context.go('/login');
    }
  }
}

class _EditableStudioRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _EditableStudioRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF6F5F2),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.goldMuted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.edit_outlined,
                size: 17,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FigmaMenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool showPencil;
  final VoidCallback onTap;

  const _FigmaMenuRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.showPencil,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFF4F3EF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 19, color: AppColors.textPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showPencil) ...[
              const Icon(
                Icons.edit_outlined,
                size: 16,
                color: AppColors.neutralSubtext,
              ),
              const SizedBox(width: 4),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textLight,
            ),
          ],
        ),
      ),
    );
  }
}
