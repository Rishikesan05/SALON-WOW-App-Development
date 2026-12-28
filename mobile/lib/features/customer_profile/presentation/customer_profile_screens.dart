import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../application/customer_profile_providers.dart';
import 'widgets/change_password_sheet.dart';
import 'widgets/delete_account_widgets.dart';
import 'widgets/edit_profile_widgets.dart';
import 'widgets/last_stylist_rebook_card.dart';
import 'widgets/preference_picker_sheet.dart';
import 'widgets/privacy_widgets.dart';
import 'widgets/profile_bottom_nav.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_menu_card.dart';
import 'widgets/profile_shared_widgets.dart';
import 'widgets/profile_stats_row.dart';
import 'widgets/settings_widgets.dart';

/// Screen 28 - Customer Profile.
class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(customerProfileProvider);
    final preferences = ref.watch(customerPreferencesProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Stack(
              children: [
                Column(
                  children: [
                    const ProfileTopBar(
                      title: 'Profile',
                      showBack: false,
                    ),
                    Expanded(
                      child: profile.when(
                        loading: () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        error: (error, _) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  error.toString(),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: () => ref
                                      .read(customerProfileProvider.notifier)
                                      .refresh(),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        data: (item) => RefreshIndicator(
                          onRefresh: () => ref
                              .read(customerProfileProvider.notifier)
                              .refresh(),
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                            children: [
                              ProfileHeaderCard(profile: item),
                              const SizedBox(height: 12),
                              ProfileStatsRow(profile: item),
                              const SizedBox(height: 12),
                              LastStylistRebookCard(
                                profile: item,
                                onRebook: () =>
                                    context.push('/booking/select-stylist'),
                              ),
                              const SizedBox(height: 12),
                              ProfileMenuCard(
                                notificationsEnabled:
                                    preferences.notificationsEnabled,
                                onNotificationsChanged: (value) => ref
                                    .read(customerPreferencesProvider.notifier)
                                    .toggleNotifications(value),
                                onEditProfile: () =>
                                    context.push('/profile/edit'),
                                onSettings: () =>
                                    context.push('/profile/settings'),
                                onPrivacy: () =>
                                    context.push('/profile/privacy'),
                              ),
                              const SizedBox(height: 12),
                              ProfileLogoutCard(
                                onTap: () => showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => const _LogoutSheet(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    child: ProfileBottomNav(selectedIndex: 4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen 29 - Edit Profile.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _location = TextEditingController();
  String _gender = 'Male';
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _location.dispose();
    super.dispose();
  }

  void _populate({
    required String name,
    required String phone,
    required String email,
    required String location,
    required String gender,
  }) {
    _name.text = name;
    _phone.text = phone;
    _email.text = email;
    _location.text = location;
    _gender = gender == 'Female' ? 'Female' : 'Male';
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(customerProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                const ProfileTopBar(title: 'Edit Profile'),
                Expanded(
                  child: profile.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Center(child: Text(error.toString())),
                    data: (item) {
                      if (!_loaded) {
                        _populate(
                          name: item.name,
                          phone: item.phone,
                          email: item.email,
                          location: item.location,
                          gender: item.gender,
                        );
                        _loaded = true;
                      }
                      return Form(
                        key: _formKey,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                          children: [
                            EditProfileAvatarPicker(
                              avatarUrl: item.avatarUrl,
                              initials: item.initials,
                              onPickPhoto: () {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Photo upload will be available soon.',
                                      ),
                                    ),
                                  );
                              },
                            ),
                            const SizedBox(height: 22),
                            const ProfileSectionLabel('Full Name'),
                            ProfileLabeledTextField(
                              controller: _name,
                              leadingIcon: Icons.person_outline_rounded,
                              hintText: 'Kasun Perera',
                              validator: (value) =>
                                  (value == null || value.trim().length < 2)
                                      ? 'Enter a valid name'
                                      : null,
                            ),
                            const SizedBox(height: 16),
                            const ProfileSectionLabel('Phone Number'),
                            ProfilePhoneField(
                              controller: _phone,
                              validator: (value) {
                                final cleaned = (value ?? '')
                                    .replaceAll(RegExp(r'\s+'), '')
                                    .trim();
                                return RegExp(r'^(\+94|0)[0-9]{9}$')
                                        .hasMatch(cleaned)
                                    ? null
                                    : 'Use a valid Sri Lanka phone number';
                              },
                            ),
                            const SizedBox(height: 16),
                            const ProfileSectionLabel('Email Address'),
                            ProfileLabeledTextField(
                              controller: _email,
                              leadingIcon: Icons.mail_outline_rounded,
                              hintText: 'kasun.perera@example.com',
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) =>
                                  (value == null || !value.contains('@'))
                                      ? 'Enter a valid email'
                                      : null,
                            ),
                            const SizedBox(height: 16),
                            const ProfileSectionLabel('Gender Identity'),
                            GenderSegmentedToggle(
                              selected: _gender,
                              onChanged: (value) =>
                                  setState(() => _gender = value),
                            ),
                            const SizedBox(height: 16),
                            const ProfileSectionLabel('City / Location'),
                            ProfileLabeledTextField(
                              controller: _location,
                              leadingIcon: Icons.location_on_outlined,
                              hintText: 'Pambahinna, Belihuloya',
                              trailing: const Icon(
                                Icons.my_location_rounded,
                                size: 18,
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(height: 26),
                            SizedBox(
                              height: 50,
                              child: FilledButton(
                                key: const Key('edit_profile_save'),
                                onPressed: _saving
                                    ? null
                                    : () async {
                                        if (!_formKey.currentState!.validate()) {
                                          return;
                                        }
                                        setState(() => _saving = true);
                                        await ref
                                            .read(customerProfileProvider
                                                .notifier)
                                            .updateProfileData(
                                              name: _name.text,
                                              phone: _phone.text,
                                              email: _email.text,
                                              location: _location.text,
                                              gender: _gender,
                                            );
                                        if (mounted) {
                                          setState(() => _saving = false);
                                          if (context.mounted) context.pop();
                                        }
                                      },
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.pureBlack,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: _saving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Save Changes',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _populate(
                                    name: item.name,
                                    phone: item.phone,
                                    email: item.email,
                                    location: item.location,
                                    gender: item.gender,
                                  );
                                });
                                context.pop();
                              },
                              child: Text(
                                'Cancel & Revert',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF6B665D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen 30 - Settings & Preferences.
class SettingsPreferencesScreen extends ConsumerWidget {
  const SettingsPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(customerPreferencesProvider);
    final notifier = ref.read(customerPreferencesProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                const ProfileTopBar(title: 'Settings & Preferences'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      const ProfileSectionLabel('Preferences'),
                      ProfileSurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            SettingsNavTile(
                              icon: Icons.language_rounded,
                              title: 'App Language',
                              trailingValue: prefs.language,
                              onTap: () async {
                                final picked = await showPreferencePickerSheet(
                                  context: context,
                                  title: 'Select Language',
                                  options: const ['English', 'සිංහල', 'தமிழ்'],
                                  selected: prefs.language,
                                );
                                if (picked != null) {
                                  notifier.setLanguage(picked);
                                }
                              },
                            ),
                            const SettingsDivider(),
                            SettingsSwitchTile(
                              icon: Icons.calendar_today_outlined,
                              title: 'Sync Appointments to Calendar',
                              subtitle: 'Automatically save bookings to device',
                              value: prefs.syncCalendar,
                              onChanged: notifier.toggleSyncCalendar,
                            ),
                            const SettingsDivider(),
                            SettingsNavTile(
                              icon: Icons.wb_sunny_outlined,
                              title: 'Appearance',
                              trailingValue: prefs.appearance,
                              onTap: () async {
                                final picked = await showPreferencePickerSheet(
                                  context: context,
                                  title: 'Appearance',
                                  options: const [
                                    'Light (System)',
                                    'Light',
                                    'Dark',
                                  ],
                                  selected: prefs.appearance,
                                );
                                if (picked != null) {
                                  notifier.setAppearance(picked);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const ProfileSectionLabel('Notifications'),
                      ProfileSurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            SettingsSwitchTile(
                              icon: Icons.notifications_none_rounded,
                              title: 'Appointment Reminders',
                              subtitle: '24h and 2h alerts before salon visits',
                              value: prefs.appointmentReminders,
                              onChanged: notifier.toggleAppointmentReminders,
                            ),
                            const SettingsDivider(),
                            SettingsSwitchTile(
                              icon: Icons.local_offer_outlined,
                              title: 'Offers & Promotions',
                              subtitle: 'Seasonal discounts and package deals',
                              value: prefs.offersPromotions,
                              onChanged: notifier.toggleOffersPromotions,
                            ),
                            const SettingsDivider(),
                            SettingsSwitchTile(
                              icon: Icons.auto_awesome_outlined,
                              title: 'Hair Care Rituals',
                              subtitle: 'Tailored recommendations and care',
                              value: prefs.hairCareRituals,
                              onChanged: notifier.toggleHairCareRituals,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const ProfileSectionLabel('Security'),
                      ProfileSurfaceCard(
                        padding: EdgeInsets.zero,
                        child: SettingsNavTile(
                          icon: Icons.lock_outline_rounded,
                          title: 'Change Password',
                          subtitle: 'Last changed 3 months ago',
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const ChangePasswordSheet(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const ProfileSectionLabel('Account'),
                      ProfileSurfaceCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.error.withValues(alpha: 0.25),
                        child: SettingsNavTile(
                          icon: Icons.delete_outline_rounded,
                          title: 'Delete Account',
                          subtitle: 'Permanently remove your account and points',
                          isDestructive: true,
                          onTap: () => context.push('/profile/delete'),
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
}

/// Screen 32 - Privacy & Policy.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                const ProfileTopBar(title: 'Privacy Policy'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    children: [
                      const PrivacyMetaHeader(),
                      const SizedBox(height: 14),
                      ProfileSurfaceCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Care & Confidentiality',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'At Salon WOW, your personal grooming notes, appointment records, and hair styling imagery are safeguarded with strict confidentiality and meticulous care.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                height: 1.5,
                                color: const Color(0xFF6B665D),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const PrivacyHighlightCard(
                        icon: Icons.person_outline_rounded,
                        iconBgColor: Color(0xFFF1EFEA),
                        iconColor: AppColors.textPrimary,
                        title: 'Personal Information',
                        body:
                            'Name, contact details, and booking history are securely held purely to coordinate your atelier appointments.',
                      ),
                      const SizedBox(height: 10),
                      PrivacyHighlightCard(
                        icon: Icons.auto_awesome_outlined,
                        iconBgColor: AppColors.accent.withValues(alpha: 0.14),
                        iconColor: AppColors.accent,
                        title: 'AI Hair Recommendation',
                        body:
                            'Photos are processed privately in real-time, never shared or used for public training, and can be purged anytime.',
                      ),
                      const SizedBox(height: 10),
                      const PrivacyHighlightCard(
                        icon: Icons.verified_user_outlined,
                        iconBgColor: Color(0xFFF1EFEA),
                        iconColor: AppColors.textPrimary,
                        title: 'Your Privacy Rights',
                        body:
                            'You retain complete control to review, export, or permanently delete your salon records whenever you choose.',
                      ),
                      const SizedBox(height: 18),
                      const ProfileSectionLabel('Terms & Conditions'),
                      ProfileSurfaceCard(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          'By accessing or continuing to use the Salon WOW app and services, you automatically accept and agree to be bound by our Terms of Service and this Privacy Policy. No separate confirmation is required.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            height: 1.5,
                            color: const Color(0xFF6B665D),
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
}

/// Screen 31 - Delete Account.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _deleting = false;
  String? _errorText;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    final password = _passwordController.text;
    if (password.trim().isEmpty) {
      setState(() => _errorText = 'Please enter your current password.');
      return;
    }
    setState(() {
      _deleting = true;
      _errorText = null;
    });
    try {
      await ref
          .read(customerProfileProvider.notifier)
          .deleteAccount(password: password);
      if (mounted) context.go('/login');
    } catch (e) {
      if (mounted) setState(() => _errorText = e.toString());
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                const ProfileTopBar(title: 'Delete Account'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: [
                      Center(
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person_remove_outlined,
                            size: 26,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Delete Your Account',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'This action is permanent and cannot be undone.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: const Color(0xFF8C877E),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const DeleteAccountLossCard(),
                      const SizedBox(height: 14),
                      DeletePasswordCard(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        errorText: _errorText,
                        onToggleObscure: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 50,
                        child: FilledButton.icon(
                          key: const Key('delete_account_confirm_button'),
                          onPressed: _deleting ? null : _confirmDelete,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.errorMaterial,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: _deleting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                ),
                          label: Text(
                            _deleting
                                ? 'Deleting...'
                                : 'Permanently Delete Account',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          key: const Key('delete_account_keep_button'),
                          onPressed: _deleting ? null : () => context.pop(),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: Color(0xFFE6E3DC)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Keep My Account',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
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
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _LogoutSheet extends StatelessWidget {
  const _LogoutSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Log out of Salon WOW?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Logout'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
