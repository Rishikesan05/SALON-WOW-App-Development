import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../data/service_models.dart';
import 'service_card.dart' show formatLkrPrice;

/// Small Active / Inactive badge used on admin service cards.
class AdminServiceStatusBadge extends StatelessWidget {
  final bool isActive;

  const AdminServiceStatusBadge({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.success.withValues(alpha: 0.14)
            : AppColors.secondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isActive ? AppColors.success : AppColors.neutralSubtext,
        ),
      ),
    );
  }
}

/// Admin card displaying a service with Edit and Deactivate/Activate actions.
class AdminServiceCard extends StatelessWidget {
  final SalonService service;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleActive;
  final bool busy;

  const AdminServiceCard({
    super.key,
    required this.service,
    this.onEdit,
    this.onToggleActive,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final description = service.description;
    final stylistName = service.stylist?.name;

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
              _AdminCategoryBadge(category: service.category),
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
                            service.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AdminServiceStatusBadge(isActive: service.isActive),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _AdminPill(label: service.category.label),
                        _AdminMeta(
                          icon: Icons.timer_outlined,
                          label: '${service.durationMinutes} min',
                        ),
                        if (service.pointsReward > 0)
                          _AdminMeta(
                            icon: Icons.star_rounded,
                            label: '+${service.pointsReward} pts',
                          ),
                        if (stylistName != null && stylistName.isNotEmpty)
                          _AdminMeta(
                            icon: Icons.person_outline_rounded,
                            label: stylistName,
                          )
                        else if (service.stylistId.isNotEmpty)
                          _AdminMeta(
                            icon: Icons.person_outline_rounded,
                            label: 'ID: ${service.stylistId}',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (description != null) ...[
            const SizedBox(height: 8),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.neutralSubtext,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatLkrPrice(service.price),
                  style: AppTextStyles.label.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (busy)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else ...[
                TextButton(
                  onPressed: onEdit,
                  child: const Text('Edit'),
                ),
                const SizedBox(width: 4),
                TextButton(
                  onPressed: onToggleActive,
                  child: Text(service.isActive ? 'Deactivate' : 'Activate'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminCategoryBadge extends StatelessWidget {
  final ServiceCategory category;

  const _AdminCategoryBadge({required this.category});

  IconData _icon() {
    switch (category) {
      case ServiceCategory.men:
        return Icons.face_6_rounded;
      case ServiceCategory.women:
        return Icons.auto_awesome_rounded;
      case ServiceCategory.kids:
        return Icons.child_care_rounded;
      case ServiceCategory.unisex:
        return Icons.content_cut_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.secondary,
            AppColors.goldMuted.withValues(alpha: 0.28),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(_icon(), size: 26, color: AppColors.goldMuted),
    );
  }
}

class _AdminPill extends StatelessWidget {
  final String label;

  const _AdminPill({required this.label});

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

class _AdminMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _AdminMeta({required this.icon, required this.label});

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

/// Empty state for admin services list.
class AdminServiceEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onClearFilters;
  final VoidCallback? onAdd;

  const AdminServiceEmptyState({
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
              'No services found',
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
                    child: const Text('Add Service'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Form result returned from the admin service bottom sheet.
class AdminServiceFormData {
  final String stylistId;
  final ServiceCategory category;
  final String name;
  final String? description;
  final double price;
  final int durationMinutes;
  final int pointsReward;
  final bool isActive;

  const AdminServiceFormData({
    required this.stylistId,
    required this.category,
    required this.name,
    this.description,
    required this.price,
    required this.durationMinutes,
    required this.pointsReward,
    required this.isActive,
  });
}

/// Modal bottom sheet for creating or editing a service.
class AdminServiceFormSheet extends StatefulWidget {
  final SalonService? initial;

  const AdminServiceFormSheet({super.key, this.initial});

  static Future<AdminServiceFormData?> show(
    BuildContext context, {
    SalonService? initial,
  }) {
    return showModalBottomSheet<AdminServiceFormData>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AdminServiceFormSheet(initial: initial),
    );
  }

  @override
  State<AdminServiceFormSheet> createState() => _AdminServiceFormSheetState();
}

class _AdminServiceFormSheetState extends State<AdminServiceFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _stylistController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _durationController;
  late final TextEditingController _pointsController;

  late ServiceCategory _category;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _stylistController = TextEditingController(
      text: initial?.stylistId ?? initial?.stylist?.stylistId ?? '',
    );
    _descriptionController =
        TextEditingController(text: initial?.description ?? '');
    _priceController = TextEditingController(
      text: initial == null ? '' : initial.price.toString(),
    );
    _durationController = TextEditingController(
      text: initial == null ? '' : initial.durationMinutes.toString(),
    );
    _pointsController = TextEditingController(
      text: initial == null ? '0' : initial.pointsReward.toString(),
    );
    _category = initial?.category ?? ServiceCategory.unisex;
    _isActive = initial?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _stylistController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    final duration = int.tryParse(_durationController.text.trim()) ?? 0;
    final points = int.tryParse(_pointsController.text.trim()) ?? 0;
    final desc = _descriptionController.text.trim();

    Navigator.of(context).pop(
      AdminServiceFormData(
        stylistId: _stylistController.text.trim(),
        category: _category,
        name: _nameController.text.trim(),
        description: desc.isEmpty ? null : desc,
        price: price,
        durationMinutes: duration,
        pointsReward: points,
        isActive: _isActive,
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
                isEdit ? 'Edit Service' : 'Add Service',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('admin_service_name_field'),
                controller: _nameController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Service Name',
                  hintText: 'e.g. Haircut & Styling',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Service name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('admin_service_stylist_field'),
                controller: _stylistController,
                decoration: const InputDecoration(
                  labelText: 'Stylist ID (UUID)',
                  hintText: 'e.g. 3f1c...',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Stylist ID is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              const Text('Category', style: AppTextStyles.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ServiceCategory.values.map((c) {
                  return ChoiceChip(
                    key: Key('admin_service_category_${c.name}'),
                    label: Text(c.label),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('admin_service_description_field'),
                controller: _descriptionController,
                maxLines: 3,
                maxLength: 255,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Short service description...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('admin_service_price_field'),
                      controller: _priceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Price (LKR)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final parsed = double.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Enter a valid price';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      key: const Key('admin_service_duration_field'),
                      controller: _durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Duration (min)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 5) {
                          return 'Min 5 minutes';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('admin_service_points_field'),
                controller: _pointsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'WOW Points Reward',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final parsed = int.tryParse(value?.trim() ?? '0');
                  if (parsed == null || parsed < 0) {
                    return 'Enter 0 or more';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 4),
              SwitchListTile.adaptive(
                key: const Key('admin_service_active_switch'),
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Active (visible to customers)',
                  style: AppTextStyles.label,
                ),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
              const SizedBox(height: 12),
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
                      key: const Key('admin_service_submit_button'),
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.cardBackground,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(isEdit ? 'Save Changes' : 'Add Service'),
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