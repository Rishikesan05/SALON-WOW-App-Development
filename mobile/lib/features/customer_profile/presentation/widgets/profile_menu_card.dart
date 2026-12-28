import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import 'profile_shared_widgets.dart';

/// Grouped navigation card for Screen 28 (Edit Profile, Settings, Notifications, Privacy).
class ProfileMenuCard extends StatelessWidget {
  final bool notificationsEnabled;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onEditProfile;
  final VoidCallback onSettings;
  final VoidCallback onPrivacy;

  const ProfileMenuCard({
    super.key,
    required this.notificationsEnabled,
    required this.onNotificationsChanged,
    required this.onEditProfile,
    required this.onSettings,
    required this.onPrivacy,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSurfaceCard(
      padding: EdgeInsets.zero,
      radius: 16,
      child: Column(
        children: [
          _MenuRow(
            key: const Key('profile_menu_edit'),
            icon: Icons.edit_outlined,
            title: 'Edit Profile',
            onTap: onEditProfile,
          ),
          const _CardDivider(),
          _MenuRow(
            key: const Key('profile_menu_settings'),
            icon: Icons.tune_rounded,
            title: 'Settings & Preferences',
            onTap: onSettings,
          ),
          const _CardDivider(),
          _MenuRow(
            key: const Key('profile_menu_notifications'),
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            trailing: ProfileToggleSwitch(
              value: notificationsEnabled,
              onChanged: onNotificationsChanged,
            ),
            onTap: () => onNotificationsChanged(!notificationsEnabled),
          ),
          const _CardDivider(),
          _MenuRow(
            key: const Key('profile_menu_privacy'),
            icon: Icons.verified_user_outlined,
            title: 'Privacy Policy',
            onTap: onPrivacy,
          ),
        ],
      ),
    );
  }
}

/// Separate crimson-accented Log Out card with app version badge on Screen 28.
class ProfileLogoutCard extends StatelessWidget {
  final VoidCallback onTap;
  final String version;

  const ProfileLogoutCard({
    super.key,
    required this.onTap,
    this.version = 'v2.4.1',
  });

  @override
  Widget build(BuildContext context) {
    return ProfileSurfaceCard(
      padding: EdgeInsets.zero,
      radius: 16,
      child: InkWell(
        key: const Key('profile_logout_button'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Icon(
                Icons.logout_rounded,
                size: 20,
                color: AppColors.error,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Log Out',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
              Text(
                version,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: const Color(0xFF9C968C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MenuRow({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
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
            Icon(icon, size: 20, color: AppColors.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Color(0xFF9C968C),
                ),
          ],
        ),
      ),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 48,
      endIndent: 16,
      color: Color(0xFFF1EFEA),
    );
  }
}
