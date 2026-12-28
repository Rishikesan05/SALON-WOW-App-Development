import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

/// Admin Settings & Preferences screen (Figma Admin Screen 17).
class AdminSettingsPreferencesScreen extends StatefulWidget {
  const AdminSettingsPreferencesScreen({super.key});

  @override
  State<AdminSettingsPreferencesScreen> createState() =>
      _AdminSettingsPreferencesScreenState();
}

class _AdminSettingsPreferencesScreenState
    extends State<AdminSettingsPreferencesScreen> {
  String _language = 'English';
  String _theme = 'Warm Luxury';
  bool _syncSchedule = true;
  bool _biometricUnlock = false;

  Future<void> _pickOption({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              for (final opt in options)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    opt,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight:
                          opt == current ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  trailing: opt == current
                      ? const Icon(Icons.check_circle_rounded,
                          color: AppColors.goldMuted)
                      : null,
                  onTap: () {
                    onSelected(opt);
                    Navigator.of(ctx).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showChangePasswordDialog() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Change Password',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              if (newCtrl.text.trim().length < 6 ||
                  newCtrl.text.trim() != confirmCtrl.text.trim()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Passwords must match (min 6 characters).'),
                  ),
                );
                return;
              }
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password preference updated.'),
                ),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Settings & Preferences',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          _sectionTitle('PREFERENCES'),
          const SizedBox(height: 8),
          _CardGroup(
            children: [
              ListTile(
                key: const Key('admin_settings_language_tile'),
                leading: const _IconBox(icon: Icons.language_rounded),
                title: Text(
                  'Language',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  _language,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _pickOption(
                  title: 'Select Language',
                  options: const ['English', 'Sinhala', 'Tamil'],
                  current: _language,
                  onSelected: (v) => setState(() => _language = v),
                ),
              ),
              const Divider(height: 1, indent: 64),
              SwitchListTile.adaptive(
                key: const Key('admin_settings_sync_switch'),
                secondary: const _IconBox(icon: Icons.sync_rounded),
                title: Text(
                  'Sync Schedule',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Auto-refresh bookings & floor capacity',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                activeTrackColor: AppColors.goldMuted,
                value: _syncSchedule,
                onChanged: (v) => setState(() => _syncSchedule = v),
              ),
              const Divider(height: 1, indent: 64),
              ListTile(
                key: const Key('admin_settings_theme_tile'),
                leading: const _IconBox(icon: Icons.palette_outlined),
                title: Text(
                  'Display Theme',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  _theme,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _pickOption(
                  title: 'Display Theme',
                  options: const ['Warm Luxury', 'Light', 'System Default'],
                  current: _theme,
                  onSelected: (v) => setState(() => _theme = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _sectionTitle('SECURITY & ACCESS'),
          const SizedBox(height: 8),
          _CardGroup(
            children: [
              ListTile(
                key: const Key('admin_settings_password_tile'),
                leading: const _IconBox(icon: Icons.lock_outline_rounded),
                title: Text(
                  'Change Password',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Update admin studio account credentials',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _showChangePasswordDialog,
              ),
              const Divider(height: 1, indent: 64),
              SwitchListTile.adaptive(
                key: const Key('admin_settings_biometric_switch'),
                secondary: const _IconBox(icon: Icons.fingerprint_rounded),
                title: Text(
                  'Biometric Unlock',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Require fingerprint or Face ID for admin access',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                activeTrackColor: AppColors.goldMuted,
                value: _biometricUnlock,
                onChanged: (v) => setState(() => _biometricUnlock = v),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              key: const Key('admin_settings_open_salon_hours'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => context.push('/admin/salon-settings'),
              icon: const Icon(Icons.storefront_outlined, size: 18),
              label: Text(
                'Salon Hours & Studio Info',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: AppColors.textSecondary,
        ),
      );
}

class _CardGroup extends StatelessWidget {
  final List<Widget> children;

  const _CardGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: Column(children: children),
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;

  const _IconBox({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 19, color: AppColors.goldMuted),
    );
  }
}
