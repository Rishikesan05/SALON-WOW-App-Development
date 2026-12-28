import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../services/presentation/widgets/service_card.dart'
    show formatLkrPrice;
import '../../data/offer_models.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const _grayscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
];

String formatOfferDate(DateTime dt) =>
    '${dt.day} ${_months[dt.month - 1]} ${dt.year}';

class OfferStatusBadge extends StatelessWidget {
  final OfferStatus status;

  const OfferStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final isActive = status == OfferStatus.active;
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

/// Admin card for a single offer matching Figma `10 Admin Offers.png`.
class AdminOfferCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleStatus;
  final bool busy;

  const AdminOfferCard({
    super.key,
    required this.offer,
    this.onEdit,
    this.onToggleStatus,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final description = offer.description;
    final isActive = offer.status == OfferStatus.active;
    final subtitle = (description != null && description.isNotEmpty)
        ? description
        : 'Valid until ${formatOfferDate(offer.validUntil)}';

    final image = Image.asset(
      AppImages.forOffer(offer.title),
      width: 76,
      height: 76,
      fit: BoxFit.cover,
    );

    return Container(
      padding: const EdgeInsets.all(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: isActive
                    ? image
                    : ColorFiltered(
                        colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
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
                            offer.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isActive
                                  ? AppColors.textPrimary
                                  : AppColors.neutralSubtext,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.drag_indicator_rounded,
                          size: 17,
                          color: Color(0xFF999999),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: const Color(0xFF6B6B6B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (offer.cashPrice <= 0)
                          Text(
                            'FREE',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: isActive
                                  ? const Color(0xFF9A6300)
                                  : AppColors.neutralSubtext,
                            ),
                          )
                        else
                          Text(
                            formatLkrPrice(offer.cashPrice),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: isActive
                                  ? AppColors.textPrimary
                                  : AppColors.neutralSubtext,
                              letterSpacing: -0.3,
                            ),
                          ),
                        if (offer.pointsCost > 0)
                          Text(
                            '${offer.pointsCost} WOW pts',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: isActive
                                  ? const Color(0xFF9A6300)
                                  : AppColors.neutralSubtext,
                            ),
                          )
                        else if (offer.cashPrice <= 0)
                          Text(
                            'Complimentary',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF7A7A7A),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF0EFEA)),
          const SizedBox(height: 10),
          Row(
            children: [
              if (busy)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              else
                _OfferToggleSwitch(
                  key: Key('offer_toggle_${offer.offerId}'),
                  value: isActive,
                  onChanged: onToggleStatus == null
                      ? null
                      : (_) => onToggleStatus!(),
                ),
              const SizedBox(width: 10),
              Text(
                isActive ? 'Active' : 'Deactivated',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? AppColors.textPrimary
                      : AppColors.neutralSubtext,
                ),
              ),
              const Spacer(),
              Material(
                color: const Color(0xFFF3F2EE),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  key: Key('offer_edit_${offer.offerId}'),
                  onTap: busy ? null : onEdit,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E3DD)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: isActive
                              ? AppColors.textPrimary
                              : AppColors.neutralSubtext,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Edit',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? AppColors.textPrimary
                                : AppColors.neutralSubtext,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OfferToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _OfferToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: value ? 'Deactivate offer' : 'Activate offer',
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          width: 46,
          height: 26,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? AppColors.pureBlack : const Color(0xFFE5E5E5),
            borderRadius: BorderRadius.circular(13),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeInOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 20,
              height: 20,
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

/// Status filter chips (`All`, `Active`, `Deactivated`) matching Figma `10 Admin Offers.png`.
class OfferFilterChips extends StatelessWidget {
  final OfferStatus? selectedStatus;
  final ValueChanged<OfferStatus?> onStatusSelected;
  final OfferTargetTier? selectedTier;
  final ValueChanged<OfferTargetTier?> onTierSelected;
  final bool showTierRow;

  const OfferFilterChips({
    super.key,
    required this.selectedStatus,
    required this.onStatusSelected,
    required this.selectedTier,
    required this.onTierSelected,
    this.showTierRow = false,
  });

  Widget _chip({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? AppColors.pureBlack : AppColors.cardBackground,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: key,
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.pureBlack : const Color(0xFFECEAE4),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statuses = <OfferStatus?>[
      null,
      OfferStatus.active,
      OfferStatus.expired,
    ];
    final tiers = <OfferTargetTier?>[
      null,
      ...OfferTargetTier.values,
    ];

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
                child: _chip(
                  key: Key('offer_status_chip_$label'),
                  label: label,
                  selected: selectedStatus == status,
                  onTap: () => onStatusSelected(status),
                ),
              );
            }).toList(),
          ),
        ),
        if (showTierRow) ...[
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: tiers.map((tier) {
                final label = tier?.label ?? 'All Tiers';
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _chip(
                    key: Key('offer_tier_chip_$label'),
                    label: label,
                    selected: selectedTier == tier,
                    onTap: () => onTierSelected(tier),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class OfferEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onClearFilters;
  final VoidCallback? onAdd;

  const OfferEmptyState({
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
                Icons.local_offer_outlined,
                size: 28,
                color: AppColors.goldMuted,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No offers found',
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
                    child: const Text('Add Offer'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class OfferErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const OfferErrorState({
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
              'Unable to load offers',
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

class OfferListLoading extends StatelessWidget {
  final int itemCount;

  const OfferListLoading({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: 136,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF0EFEA)),
        ),
      ),
    );
  }
}

/// Form data returned from the admin offer sheet.
class OfferFormData {
  final String stylistId;
  final String title;
  final String? description;
  final double cashPrice;
  final int pointsCost;
  final DateTime validUntil;
  final OfferTargetTier targetTier;
  final OfferStatus status;

  const OfferFormData({
    required this.stylistId,
    required this.title,
    this.description,
    required this.cashPrice,
    required this.pointsCost,
    required this.validUntil,
    required this.targetTier,
    required this.status,
  });
}

/// Modal bottom sheet used to create or edit an offer.
class AdminOfferFormSheet extends StatefulWidget {
  final Offer? initial;

  const AdminOfferFormSheet({super.key, this.initial});

  static Future<OfferFormData?> show(
    BuildContext context, {
    Offer? initial,
  }) {
    return showModalBottomSheet<OfferFormData>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AdminOfferFormSheet(initial: initial),
    );
  }

  @override
  State<AdminOfferFormSheet> createState() => _AdminOfferFormSheetState();
}

class _AdminOfferFormSheetState extends State<AdminOfferFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _stylistController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _cashPriceController;
  late final TextEditingController _pointsController;

  late OfferTargetTier _tier;
  late OfferStatus _status;
  late DateTime _validUntil;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _titleController = TextEditingController(text: initial?.title ?? '');
    _stylistController = TextEditingController(
      text: initial?.stylistId ?? initial?.stylist?.stylistId ?? '',
    );
    _descriptionController =
        TextEditingController(text: initial?.description ?? '');
    _cashPriceController = TextEditingController(
      text: initial == null ? '' : initial.cashPrice.toString(),
    );
    _pointsController = TextEditingController(
      text: initial == null ? '0' : initial.pointsCost.toString(),
    );
    _tier = initial?.targetTier ?? OfferTargetTier.all;
    _status = initial?.status ?? OfferStatus.active;
    _validUntil =
        initial?.validUntil ?? DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _stylistController.dispose();
    _descriptionController.dispose();
    _cashPriceController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _validUntil,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _validUntil = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final price = double.tryParse(_cashPriceController.text.trim()) ?? 0;
    final points = int.tryParse(_pointsController.text.trim()) ?? 0;
    final desc = _descriptionController.text.trim();

    Navigator.of(context).pop(
      OfferFormData(
        stylistId: _stylistController.text.trim(),
        title: _titleController.text.trim(),
        description: desc.isEmpty ? null : desc,
        cashPrice: price,
        pointsCost: points,
        validUntil: _validUntil,
        targetTier: _tier,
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
                isEdit ? 'Edit Offer' : 'Add Offer',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('offer_title_field'),
                controller: _titleController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Offer Name',
                  hintText: 'e.g. Midweek Scalp & Style',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Offer name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('offer_stylist_field'),
                controller: _stylistController,
                decoration: const InputDecoration(
                  labelText: 'Assigned Stylist ID (UUID)',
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
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('offer_description_field'),
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the offer details...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('offer_cash_price_field'),
                      controller: _cashPriceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Offer Price (LKR)',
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
                      key: const Key('offer_points_field'),
                      controller: _pointsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Points Cost',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Enter 0 or more';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Valid Until', style: AppTextStyles.label),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('offer_valid_until_field'),
                onPressed: _pickDate,
                icon: const Icon(Icons.event_outlined, size: 16),
                label: Text(formatOfferDate(_validUntil)),
              ),
              const SizedBox(height: 12),
              const Text('Target Customer Tier', style: AppTextStyles.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: OfferTargetTier.values.map((tier) {
                  return ChoiceChip(
                    key: Key('offer_tier_choice_${tier.apiValue}'),
                    label: Text(tier.label),
                    selected: _tier == tier,
                    onSelected: (_) => setState(() => _tier = tier),
                  );
                }).toList(),
              ),
              const SizedBox(height: 4),
              SwitchListTile.adaptive(
                key: const Key('offer_active_switch'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Active', style: AppTextStyles.label),
                value: _status == OfferStatus.active,
                onChanged: (v) => setState(
                  () => _status = v ? OfferStatus.active : OfferStatus.expired,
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
                      key: const Key('offer_submit_button'),
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.cardBackground,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(isEdit ? 'Save Changes' : 'Add Offer'),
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
