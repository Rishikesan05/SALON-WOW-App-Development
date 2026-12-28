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
class AdminPolicyEditorScreen extends ConsumerStatefulWidget {
  const AdminPolicyEditorScreen({super.key});

  @override
  ConsumerState<AdminPolicyEditorScreen> createState() =>
      _AdminPolicyEditorScreenState();
}

class _AdminPolicyEditorScreenState
    extends ConsumerState<AdminPolicyEditorScreen> {
  final _titleCtrl =
      TextEditingController(text: 'Customer Privacy & Studio Policy');
  final _dateCtrl = TextEditingController(text: 'December 2026');
  late final TextEditingController _bodyCtrl;
  bool _requireReacceptance = true;

  @override
  void initState() {
    super.initState();
    final policies = ref.read(adminPoliciesProvider);
    _bodyCtrl = TextEditingController(
      text: policies
          .asMap()
          .entries
          .map((e) => '${e.key + 1}. ${e.value.title}\n${e.value.body}')
          .join('\n\n'),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _dateCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _publish() {
    final policies = ref.read(adminPoliciesProvider);
    if (policies.isNotEmpty) {
      ref.read(adminPoliciesProvider.notifier).updatePolicy(
            policies.first.id,
            title: _titleCtrl.text.trim().isEmpty
                ? policies.first.title
                : _titleCtrl.text.trim(),
            body: _bodyCtrl.text.trim().isEmpty
                ? policies.first.body
                : _bodyCtrl.text.trim(),
          );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Policy saved & published successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final policies = ref.watch(adminPoliciesProvider);
    final words = _bodyCtrl.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    final chars = _bodyCtrl.text.length;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Policy Editor',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _publish,
              icon: const Icon(Icons.save_outlined, size: 16),
              label: Text(
                'Save',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          // Figma `16 Policy editor.png` Single White Document Card
          Container(
            key: const Key('policy_editor_header_card'),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFECEAE4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Policy Document',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Visible to clients during checkout',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Published',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1, color: Color(0xFFF0EFEA)),
                ),
                Text(
                  'Policy Title',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _titleCtrl,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF8F7F4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Effective Date',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _dateCtrl,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF8F7F4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      'Policy Content',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'B   I',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _bodyCtrl,
                  maxLines: 9,
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF8F7F4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Formatted in standard Markdown',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$words words / $chars chars',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Color(0xFFF0EFEA)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Require Re-acceptance',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Prompt clients to re-confirm on next booking',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      activeTrackColor: AppColors.primary,
                      value: _requireReacceptance,
                      onChanged: (v) =>
                          setState(() => _requireReacceptance = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              key: const Key('publish_policies_button'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _publish,
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              label: Text(
                'Save & Publish Policy',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          // Preserve section edit triggers cleanly if needed
          if (policies.isNotEmpty) const SizedBox(height: 8),
        ],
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
