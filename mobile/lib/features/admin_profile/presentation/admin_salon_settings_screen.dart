import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../application/admin_profile_providers.dart';
import '../data/admin_profile_models.dart';

/// Admin Salon Settings & Working Hours screen (Figma Admin Screen 17).
class AdminSalonSettingsScreen extends ConsumerStatefulWidget {
  const AdminSalonSettingsScreen({super.key});

  @override
  ConsumerState<AdminSalonSettingsScreen> createState() =>
      _AdminSalonSettingsScreenState();
}

class _AdminSalonSettingsScreenState
    extends ConsumerState<AdminSalonSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _opensCtrl = TextEditingController();
  final _closesCtrl = TextEditingController();
  bool _hydrated = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _opensCtrl.dispose();
    _closesCtrl.dispose();
    super.dispose();
  }

  void _hydrate(SalonSettingsModel s) {
    if (_hydrated) return;
    _nameCtrl.text = s.name;
    _phoneCtrl.text = s.phone;
    _addressCtrl.text = s.address;
    _cityCtrl.text = s.city;
    _opensCtrl.text = s.opensAt;
    _closesCtrl.text = s.closesAt;
    _hydrated = true;
  }

  Future<void> _save(SalonSettingsModel current) async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(adminSalonSettingsProvider.notifier).save(
            current.copyWith(
              name: _nameCtrl.text.trim(),
              phone: _phoneCtrl.text.trim(),
              address: _addressCtrl.text.trim(),
              city: _cityCtrl.text.trim(),
              opensAt: _opensCtrl.text.trim(),
              closesAt: _closesCtrl.text.trim(),
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Salon settings saved successfully.')),
      );
    } on AdminProfileException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(adminSalonSettingsProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Salon Settings',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(err.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () =>
                      ref.read(adminSalonSettingsProvider.notifier).refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (settings) {
          _hydrate(settings);
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                _field(
                  key: const Key('salon_name_field'),
                  controller: _nameCtrl,
                  label: 'Salon Name',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Salon name is required' : null,
                ),
                const SizedBox(height: 14),
                _field(
                  key: const Key('salon_phone_field'),
                  controller: _phoneCtrl,
                  label: 'Contact Phone (+94XXXXXXXXX)',
                  validator: (v) =>
                      RegExp(r'^\+94\d{9}$').hasMatch((v ?? '').trim())
                          ? null
                          : 'Use +94XXXXXXXXX format',
                ),
                const SizedBox(height: 14),
                _field(
                  key: const Key('salon_address_field'),
                  controller: _addressCtrl,
                  label: 'Address',
                  maxLines: 2,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Address is required' : null,
                ),
                const SizedBox(height: 14),
                _field(
                  key: const Key('salon_city_field'),
                  controller: _cityCtrl,
                  label: 'City',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'City is required' : null,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        key: const Key('salon_opens_field'),
                        controller: _opensCtrl,
                        label: 'Opens At (HH:mm)',
                        validator: _validateTime,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(
                        key: const Key('salon_closes_field'),
                        controller: _closesCtrl,
                        label: 'Closes At (HH:mm)',
                        validator: _validateTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    key: const Key('save_salon_settings_button'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _saving ? null : () => _save(settings),
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Save Settings',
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
        },
      ),
    );
  }

  String? _validateTime(String? v) {
    final val = (v ?? '').trim();
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(val)) {
      return 'Use HH:mm';
    }
    return null;
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.cardBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
      ),
    );
  }
}

/// Admin Policy Editor screen (Figma Admin Screen 16).
class AdminPolicyEditorScreen extends ConsumerWidget {
  const AdminPolicyEditorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policies = ref.watch(adminPoliciesProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Policy Editor',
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
          Container(
            key: const Key('policy_editor_header_card'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DOCUMENT METADATA',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Customer Privacy & Studio Policy',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Effective Date: December 2026',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final item in policies) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      TextButton(
                        key: Key('edit_policy_${item.id}'),
                        onPressed: () => _openEditSheet(context, ref, item),
                        child: const Text('Edit'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.body,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              key: const Key('publish_policies_button'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Studio policies published successfully.'),
                  ),
                );
              },
              icon: const Icon(Icons.publish_rounded, size: 18),
              label: Text(
                'Publish Policies',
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

  Future<void> _openEditSheet(
    BuildContext context,
    WidgetRef ref,
    SalonPolicyItem item,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _PolicyEditSheet(
        item: item,
        onSave: (title, body) {
          ref.read(adminPoliciesProvider.notifier).updatePolicy(
                item.id,
                title: title,
                body: body,
              );
        },
      ),
    );
  }
}

class _PolicyEditSheet extends StatefulWidget {
  final SalonPolicyItem item;
  final void Function(String title, String body) onSave;

  const _PolicyEditSheet({
    required this.item,
    required this.onSave,
  });

  @override
  State<_PolicyEditSheet> createState() => _PolicyEditSheetState();
}

class _PolicyEditSheetState extends State<_PolicyEditSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.item.title);
    _bodyCtrl = TextEditingController(text: widget.item.body);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Edit Policy',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('policy_title_input'),
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Policy Title',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('policy_body_input'),
            controller: _bodyCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Policy Content',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              key: const Key('save_policy_button'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () {
                if (_titleCtrl.text.trim().isEmpty ||
                    _bodyCtrl.text.trim().isEmpty) {
                  return;
                }
                widget.onSave(_titleCtrl.text, _bodyCtrl.text);
                Navigator.of(context).pop();
              },
              child: const Text('Update Policy'),
            ),
          ),
        ],
      ),
    );
  }
}
