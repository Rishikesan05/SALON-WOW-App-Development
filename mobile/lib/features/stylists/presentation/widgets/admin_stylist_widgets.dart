import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../data/stylist_models.dart';

/// Active / On Leave badge for stylist cards.
class StylistStatusBadge extends StatelessWidget {
  final StylistStatus status;

  const StylistStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final isActive = status == StylistStatus.active;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.success.withValues(alpha: 0.14)
            : AppColors.secondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isActive ? AppColors.success : AppColors.neutralSubtext,
        ),
      ),
    );
  }
}

/// Card for a single stylist with Edit and On Leave / Activate actions.
class AdminStylistCard extends StatelessWidget {
  final StylistProfile stylist;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleStatus;
  final bool busy;

  const AdminStylistCard({
    super.key,
    required this.stylist,
    this.onEdit,
    this.onToggleStatus,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = stylist.status == StylistStatus.active;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.secondary,
                      AppColors.goldMuted.withValues(alpha: 0.3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  stylist.initials,
                  style: AppTextStyles.heading3.copyWith(
                    color: AppColors.goldMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            stylist.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StylistStatusBadge(status: stylist.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stylist.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.goldMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _InfoPill(label: stylist.gender.label),
                        _MetaItem(
                          icon: Icons.workspace_premium_outlined,
                          label: '${stylist.experienceYears} yrs exp',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (stylist.specialization.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              stylist.specialization,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.neutralSubtext,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'ID: ${stylist.stylistId}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.neutralSubtext,
                  ),
                ),
              ),
              if (busy)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else ...[
                TextButton(
                  key: Key('stylist_edit_${stylist.stylistId}'),
                  onPressed: onEdit,
                  child: const Text('Edit'),
                ),
                const SizedBox(width: 4),
                TextButton(
                  key: Key('stylist_toggle_${stylist.stylistId}'),
                  onPressed: onToggleStatus,
                  child: Text(isActive ? 'On Leave' : 'Activate'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;

  const _InfoPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.goldMuted,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.neutralSubtext),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.neutralSubtext,
          ),
        ),
      ],
    );
  }
}

/// Filter chips for admin stylist status and gender.
class StylistFilterChips extends StatelessWidget {
  final StylistStatus? selectedStatus;
  final ValueChanged<StylistStatus?> onStatusSelected;
  final StylistGender? selectedGender;
  final ValueChanged<StylistGender?> onGenderSelected;

  const StylistFilterChips({
    super.key,
    required this.selectedStatus,
    required this.onStatusSelected,
    required this.selectedGender,
    required this.onGenderSelected,
  });

  @override
  Widget build(BuildContext context) {
    final statuses = <StylistStatus?>[
      null,
      StylistStatus.active,
      StylistStatus.inactive,
    ];
    final genders = <StylistGender?>[
      null,
      StylistGender.female,
      StylistGender.male,
    ];

    Widget chip({
      required Key key,
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return Material(
        color: selected ? AppColors.primary : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          key: key,
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.divider,
              ),
            ),
            child: Text(
              label,
              style: AppTextStyles.label.copyWith(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected
                    ? AppColors.cardBackground
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: statuses.map((status) {
              final label = status?.label ?? 'All';
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: chip(
                  key: Key('stylist_status_chip_$label'),
                  label: label,
                  selected: selectedStatus == status,
                  onTap: () => onStatusSelected(status),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: genders.map((gender) {
              final label = gender?.label ?? 'All Genders';
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: chip(
                  key: Key('stylist_gender_chip_$label'),
                  label: label,
                  selected: selectedGender == gender,
                  onTap: () => onGenderSelected(gender),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class StylistEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onClearFilters;
  final VoidCallback? onAdd;

  const StylistEmptyState({
    super.key,
    required this.message,
    this.onClearFilters,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.content_cut_rounded,
                size: 28,
                color: AppColors.goldMuted,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No stylists found',
              textAlign: TextAlign.center,
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.neutralSubtext,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (onClearFilters != null)
                  OutlinedButton(
                    onPressed: onClearFilters,
                    child: const Text('Clear filters'),
                  ),
                if (onAdd != null)
                  ElevatedButton(
                    onPressed: onAdd,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.cardBackground,
                    ),
                    child: const Text('Add New Stylist'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StylistErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const StylistErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.errorContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 28,
                color: AppColors.onErrorContainer,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to load stylists',
              textAlign: TextAlign.center,
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.neutralSubtext,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.cardBackground,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Retry',
                style: AppTextStyles.button.copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StylistListLoading extends StatelessWidget {
  final int itemCount;

  const StylistListLoading({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: 132,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
      ),
    );
  }
}

/// Form data returned from the stylist create/edit sheet.
class StylistFormData {
  final String name;
  final String title;
  final String specialization;
  final StylistGender gender;
  final int experienceYears;
  final StylistStatus status;

  const StylistFormData({
    required this.name,
    required this.title,
    required this.specialization,
    required this.gender,
    required this.experienceYears,
    required this.status,
  });
}

/// Modal bottom sheet used to add or edit a stylist.
class StylistFormSheet extends StatefulWidget {
  final StylistProfile? initial;

  const StylistFormSheet({super.key, this.initial});

  static Future<StylistFormData?> show(
    BuildContext context, {
    StylistProfile? initial,
  }) {
    return showModalBottomSheet<StylistFormData>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StylistFormSheet(initial: initial),
    );
  }

  @override
  State<StylistFormSheet> createState() => _StylistFormSheetState();
}

class _StylistFormSheetState extends State<StylistFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _titleController;
  late final TextEditingController _specializationController;
  late final TextEditingController _experienceController;

  late StylistGender _gender;
  late StylistStatus _status;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _titleController = TextEditingController(text: initial?.title ?? '');
    _specializationController =
        TextEditingController(text: initial?.specialization ?? '');
    _experienceController = TextEditingController(
      text: initial == null ? '' : initial.experienceYears.toString(),
    );
    _gender = initial?.gender ?? StylistGender.female;
    _status = initial?.status ?? StylistStatus.active;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _specializationController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final exp = int.tryParse(_experienceController.text.trim()) ?? 0;

    Navigator.of(context).pop(
      StylistFormData(
        name: _nameController.text.trim(),
        title: _titleController.text.trim(),
        specialization: _specializationController.text.trim(),
        gender: _gender,
        experienceYears: exp,
        status: _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEdit ? 'Edit Stylist' : 'Add New Stylist',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('stylist_name_field'),
                controller: _nameController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'e.g. Nimali Fernando',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('stylist_title_field'),
                controller: _titleController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Title / Rank',
                  hintText: 'e.g. Master Stylist / Senior Colorist',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('stylist_specialization_field'),
                controller: _specializationController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Specialization / Competencies',
                  hintText: 'e.g. Ladies Hair Styling, Ayurvedic Treatment',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Specialization is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              const Text('Gender', style: AppTextStyles.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: StylistGender.values.map((g) {
                  return ChoiceChip(
                    key: Key('stylist_gender_choice_${g.name}'),
                    label: Text(g.label),
                    selected: _gender == g,
                    onSelected: (_) => setState(() => _gender = g),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('stylist_experience_field'),
                controller: _experienceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Experience (years)',
                  hintText: 'e.g. 8',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final parsed = int.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'Enter 0 or more years';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 6),
              SwitchListTile.adaptive(
                key: const Key('stylist_active_switch'),
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Active on floor',
                  style: AppTextStyles.label,
                ),
                value: _status == StylistStatus.active,
                onChanged: (v) => setState(
                  () => _status = v ? StylistStatus.active : StylistStatus.inactive,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('stylist_submit_button'),
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.cardBackground,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(isEdit ? 'Save Changes' : 'Add Stylist'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}