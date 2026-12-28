import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

/// Figma `17 Settings & Preferences.png` (Admin) exact implementation.
class AdminSettingsPreferencesScreen extends StatefulWidget {
  const AdminSettingsPreferencesScreen({super.key});

  @override
  State<AdminSettingsPreferencesScreen> createState() =>
      _AdminSettingsPreferencesScreenState();
}

class _AdminSettingsPreferencesScreenState
    extends State<AdminSettingsPreferencesScreen> {
  String _language = 'English';
  bool _syncSchedule = true;
  bool _biometricUnlock = true;

  Future<void> _pickLanguage() async {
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
                'App Language',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              for (final opt in const ['English', 'Sinhala', 'Tamil'])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(opt),
                  trailing: opt == _language
                      ? const Icon(Icons.check_circle_rounded,
                          color: AppColors.accent)
                      : null,
                  onTap: () {
                    setState(() => _language = opt);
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
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Change Admin Password',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
                labelText: 'Confirm Password',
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
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Admin password updated.')),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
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
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        children: [
          _SectionRow(left: 'PREFERENCES', right: 'Locale & Sync'),
          const SizedBox(height: 10),
          _CardGroup(
            children: [
              ListTile(
                key: const Key('admin_settings_language_tile'),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                leading: const _IconBox(icon: Icons.translate_rounded),
                title: Text(
                  'App Language',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '$_language (Standard)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.neutralSubtext,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _language,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
                onTap: _pickLanguage,
              ),
              const Divider(height: 1, indent: 64, color: Color(0xFFF0EFEA)),
              SwitchListTile.adaptive(
                key: const Key('admin_settings_sync_switch'),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                secondary: const _IconBox(icon: Icons.event_repeat_rounded),
                title: Text(
                  'Salon Calendar Sync',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Sync appointments to salon calendar',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.neutralSubtext,
                  ),
                ),
                activeTrackColor: AppColors.primary,
                value: _syncSchedule,
                onChanged: (v) => setState(() => _syncSchedule = v),
              ),
              const Divider(height: 1, indent: 64, color: Color(0xFFF0EFEA)),
              ListTile(
                key: const Key('admin_settings_theme_tile'),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                leading: const _IconBox(icon: Icons.wb_sunny_outlined),
                title: Text(
                  'Appearance',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Light (Architectural Minimal)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.neutralSubtext,
                  ),
                ),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F0EC),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'LOCKED',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.neutralSubtext,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _SectionRow(left: 'SECURITY & ACCESS', right: 'Register Shield'),
          const SizedBox(height: 10),
          _CardGroup(
            children: [
              ListTile(
                key: const Key('admin_settings_password_tile'),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                leading: const _IconBox(icon: Icons.password_rounded),
                title: Text(
                  'Change Admin Password',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Last changed 14d ago',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.neutralSubtext,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                onTap: _showChangePasswordDialog,
              ),
              const Divider(height: 1, indent: 64, color: Color(0xFFF0EFEA)),
              SwitchListTile.adaptive(
                key: const Key('admin_settings_biometric_switch'),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                secondary: const _IconBox(icon: Icons.fingerprint_rounded),
                title: Text(
                  'Biometric Quick Unlock',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Face ID & fingerprint for salon register',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.neutralSubtext,
                  ),
                ),
                activeTrackColor: AppColors.primary,
                value: _biometricUnlock,
                onChanged: (v) => setState(() => _biometricUnlock = v),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              key: const Key('admin_settings_save_button'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Settings & preferences saved.')),
                );
              },
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              label: Text(
                'Save Changes',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  final String left;
  final String right;

  const _SectionRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          left,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
            color: AppColors.neutralSubtext,
          ),
        ),
        const Spacer(),
        Text(
          right,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            color: AppColors.textLight,
          ),
        ),
      ],
    );
  }
}

class _CardGroup extends StatelessWidget {
  final List<Widget> children;

  const _CardGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      elevation: 0.5,
      shadowColor: Colors.black12,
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
        color: const Color(0xFFF4F3EF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 19, color: AppColors.textPrimary),
    );
  }
}
