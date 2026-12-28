import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../application/customer_profile_providers.dart';
import 'widgets/last_stylist_rebook_card.dart';
import 'widgets/profile_bottom_nav.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_menu_card.dart';
import 'widgets/profile_shared_widgets.dart';
import 'widgets/profile_stats_row.dart';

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
  bool _loaded = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(customerProfileProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        backgroundColor: AppColors.canvas,
      ),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (item) {
          if (!_loaded) {
            _name.text = item.name;
            _phone.text = item.phone;
            _email.text = item.email;
            _loaded = true;
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (value) =>
                      (value == null || value.trim().length < 2)
                          ? 'Enter a valid name'
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('edit_profile_phone'),
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'Sri Lanka phone'),
                  validator: (value) {
                    final phone = value?.trim() ?? '';
                    return RegExp(r'^(\+94|0)[0-9]{9}$').hasMatch(phone)
                        ? null
                        : 'Use a valid Sri Lanka phone number';
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (value) =>
                      (value == null || !value.contains('@'))
                          ? 'Enter a valid email'
                          : null,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('edit_profile_save'),
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    await ref.read(customerProfileProvider.notifier).updateProfileData(
                          name: _name.text,
                          phone: _phone.text,
                          email: _email.text,
                        );
                    if (context.mounted) context.pop();
                  },
                  child: const Text('Save changes'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class SettingsPreferencesScreen extends StatefulWidget {
  const SettingsPreferencesScreen({super.key});

  @override
  State<SettingsPreferencesScreen> createState() =>
      _SettingsPreferencesScreenState();
}

class _SettingsPreferencesScreenState
    extends State<SettingsPreferencesScreen> {
  bool notifications = true;
  bool offers = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & preferences')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Booking notifications'),
            value: notifications,
            onChanged: (value) => setState(() => notifications = value),
          ),
          SwitchListTile(
            title: const Text('Offer updates'),
            value: offers,
            onChanged: (value) => setState(() => offers = value),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.dark_mode_outlined),
            title: Text('Appearance'),
            subtitle: Text('Light theme'),
          ),
        ],
      ),
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & policy')),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your privacy matters',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            SizedBox(height: 12),
            Text(
              'Salon WOW uses your profile and booking information only to provide salon services, recommendations, and account support.',
            ),
          ],
        ),
      ),
    );
  }
}

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delete account')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Deleting your account removes access to your booking history and WOW Points.',
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                onPressed: () => context.pop(),
                child: const Text('Confirm delete'),
              ),
            ),
          ],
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
