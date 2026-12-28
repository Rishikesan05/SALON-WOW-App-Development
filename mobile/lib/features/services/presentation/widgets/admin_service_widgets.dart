import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../data/service_models.dart';
import 'service_card.dart' show formatLkrPrice;

const _grayscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
];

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

/// Admin card displaying a service matching Figma `07 Admin Services.png`.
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
    final stylistLabel = (stylistName != null && stylistName.isNotEmpty)
        ? 'Stylist: $stylistName'
        : (service.stylistId.isNotEmpty
            ? 'Stylist ID: ${service.stylistId}'
            : null);

    final image = Image.asset(
      AppImages.forService(
        name: service.name,
        category: service.category.name,
      ),
      width: 76,
      height: 76,
      fit: BoxFit.cover,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0EFEA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: service.isActive
                      ? image
                      : ColorFiltered(
                          colorFilter:
                              const ColorFilter.matrix(_grayscaleMatrix),
                          child: Opacity(opacity: 0.72, child: image),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              service.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: service.isActive
                                    ? AppColors.textPrimary
                                    : AppColors.neutralSubtext,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F0EC),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              service.category.apiValue,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF555555),
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (description != null && description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: const Color(0xFF626262),
                            height: 1.35,
                          ),
                        ),
                      ],
                      if (stylistLabel != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 13,
                              color: Color(0xFF626262),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                stylistLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: const Color(0xFF5A5A5A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFCFBFA),
              border: Border(
                top: BorderSide(color: Color(0xFFF3F2EE)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatLkrPrice(service.price),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: service.isActive
                                ? AppColors.textPrimary
                                : AppColors.neutralSubtext,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 5),
                          child: Text(
                            '·',
                            style: TextStyle(
                              color: Color(0xFFADADAD),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.access_time_rounded,
                          size: 13,
                          color: Color(0xFF6E6E6E),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${service.durationMinutes} min',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6E6E6E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (busy)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                else ...[
                  _ServiceToggleSwitch(
                    key: Key('admin_service_toggle_${service.serviceId}'),
                    value: service.isActive,
                    onChanged: onToggleActive == null
                        ? null
                        : (_) => onToggleActive!(),
                  ),
                  const SizedBox(width: 7),
                  Material(
                    color: const Color(0xFFFCE2B6),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      key: Key('admin_service_edit_${service.serviceId}'),
                      onTap: onEdit,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6.5,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.edit_outlined,
                              size: 13.5,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Edit',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F1EE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.drag_indicator_rounded,
                      size: 15,
                      color: Color(0xFF5A5A5A),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _ServiceToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: value ? 'Deactivate service' : 'Activate service',
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          width: 44,
          height: 24,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: value ? AppColors.pureBlack : const Color(0xFFE5E5E5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeInOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
