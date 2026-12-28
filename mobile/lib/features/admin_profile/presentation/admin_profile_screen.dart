import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/admin_bottom_nav_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../application/admin_profile_providers.dart';
import 'admin_salon_settings_screen.dart';
import 'admin_settings_preferences_screen.dart';

/// Admin Profile Hub (Figma Admin Screen 13 & Logout Confirmation Screen 18).
class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider)?.user;
    final salonAsync = ref.watch(adminSalonSettingsProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 4),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Admin Profile',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            key: const Key('admin_profile_notifications_button'),
            tooltip: 'Notifications & Broadcasts',
            onPressed: () => context.push('/admin/notifications'),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          _buildProfileHeader(
            name: user?.fullName ?? 'Salon WOW Admin',
            email: user?.email ?? 'admin@salonwow.lk',
            phone: user?.phone ?? '+94771234567',
            salonSubtitle: salonAsync.maybeWhen(
              data: (s) => '${s.name} · ${s.opensAt} - ${s.closesAt}',
              orElse: () => 'Salon WOW · Pambahinna',
            ),
          ),
          const SizedBox(height: 20),
          _buildSectionLabel('SALON CONFIGURATION'),
          const SizedBox(height: 8),
          _AdminMenuTile(
            key: const Key('admin_profile_salon_settings_tile'),
            icon: Icons.storefront_outlined,
            title: 'Salon Settings & Working Hours',
            subtitle: 'Update address, phone, opening & closing hours',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AdminSalonSettingsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _AdminMenuTile(
            key: const Key('admin_profile_policy_editor_tile'),
            icon: Icons.policy_outlined,
            title: 'Policy Editor',
            subtitle: 'Booking, cancellation, loyalty & privacy policies',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AdminPolicyEditorScreen(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _AdminMenuTile(
            key: const Key('admin_profile_settings_preferences_tile'),
            icon: Icons.tune_rounded,
            title: 'Settings & Preferences',
            subtitle: 'Language, schedule sync, display theme & security',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AdminSettingsPreferencesScreen(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _AdminMenuTile(
            key: const Key('admin_profile_wow_points_tile'),
            icon: Icons.stars_rounded,
            title: 'WOW Points System',
            subtitle: 'Reward tiers, conversion rules & customer balances',
            onTap: () => context.push('/admin/loyalty'),
          ),
          const SizedBox(height: 20),
          _buildSectionLabel('OPERATIONS SHORTCUTS'),
          const SizedBox(height: 8),
          _AdminMenuTile(
            key: const Key('admin_profile_services_tile'),
            icon: Icons.content_cut_rounded,
            title: 'Manage Services',
            subtitle: 'Edit catalog categories, LKR pricing & duration',
            onTap: () => context.push('/admin/services'),
          ),
          const SizedBox(height: 10),
          _AdminMenuTile(
            key: const Key('admin_profile_stylists_tile'),
            icon: Icons.people_outline_rounded,
            title: 'Stylist Management',
            subtitle: 'Floor capacity, specializations & active status',
            onTap: () => context.push('/admin/stylists'),
          ),
          const SizedBox(height: 10),
          _AdminMenuTile(
            key: const Key('admin_profile_schedule_tile'),
            icon: Icons.event_busy_rounded,
            title: 'Schedule Blocks',
            subtitle: 'Holidays, maintenance & stylist leave windows',
            onTap: () => context.push('/admin/schedule-blocks'),
          ),
          const SizedBox(height: 10),
          _AdminMenuTile(
            key: const Key('admin_profile_offers_tile'),
            icon: Icons.local_offer_outlined,
            title: 'Manage Offers',
            subtitle: 'Promotional packages & WOW Points redemptions',
            onTap: () => context.push('/admin/offers'),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              key: const Key('admin_profile_logout_button'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => _confirmLogout(context, ref),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(
                'Sign Out of Admin',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader({
    required String name,
    required String email,
    required String phone,
    required String salonSubtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'A',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$email · $phone',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    salonSubtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: AppColors.textSecondary,
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out of Admin?'),
        content: const Text(
          'You will need to sign in again with administrator credentials to manage Salon WOW.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('admin_logout_confirm_button'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign Out'),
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

class _AdminMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AdminMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
