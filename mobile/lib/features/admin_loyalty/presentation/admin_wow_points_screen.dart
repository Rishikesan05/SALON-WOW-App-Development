import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../application/admin_loyalty_providers.dart';
import '../data/admin_loyalty_models.dart';

/// Admin WOW Points System & Customer Directory screen (Figma Admin Screen 15).
class AdminWowPointsScreen extends ConsumerStatefulWidget {
  const AdminWowPointsScreen({super.key});

  @override
  ConsumerState<AdminWowPointsScreen> createState() =>
      _AdminWowPointsScreenState();
}

class _AdminWowPointsScreenState extends ConsumerState<AdminWowPointsScreen> {
  final _searchCtrl = TextEditingController();
  int _pointsPerHundredLkr = 10;
  bool _welcomeBonusEnabled = true;
  int _goldThreshold = 300;
  int _platinumThreshold = 1000;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openRulesSheet() async {
    final rateCtrl = TextEditingController(text: '$_pointsPerHundredLkr');
    final goldCtrl = TextEditingController(text: '$_goldThreshold');
    final platCtrl = TextEditingController(text: '$_platinumThreshold');
    bool bonus = _welcomeBonusEnabled;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WOW Points Rules & Tiers',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: rateCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Points per LKR 100 spent',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: goldCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Gold Tier (pts)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: platCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Platinum Tier (pts)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Automated Welcome Bonus (+100 pts)'),
                activeTrackColor: AppColors.goldMuted,
                value: bonus,
                onChanged: (v) => setSheet(() => bonus = v),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  onPressed: () {
                    setState(() {
                      _pointsPerHundredLkr =
                          int.tryParse(rateCtrl.text.trim()) ??
                              _pointsPerHundredLkr;
                      _goldThreshold = int.tryParse(goldCtrl.text.trim()) ??
                          _goldThreshold;
                      _platinumThreshold =
                          int.tryParse(platCtrl.text.trim()) ??
                              _platinumThreshold;
                      _welcomeBonusEnabled = bonus;
                    });
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('WOW Points rules updated.'),
                      ),
                    );
                  },
                  child: const Text('Save Rules'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    rateCtrl.dispose();
    goldCtrl.dispose();
    platCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(adminLoyaltyQueryProvider);
    final customersAsync = ref.watch(adminCustomersProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'WOW Points System',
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
            child: Container(
              key: const Key('admin_wow_points_overview_card'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFCEFD3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          color: AppColors.goldMuted,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Loyalty Engine',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '1 pt / LKR 100 · ${_welcomeBonusEnabled ? "+100 Welcome Bonus" : "Bonus Off"}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                color: AppColors.neutralSubtext,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        key: const Key('admin_wow_points_rules_button'),
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFFCEFD3),
                          foregroundColor: AppColors.goldMuted,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _openRulesSheet,
                        child: const Text(
                          '• Active ✎',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _TierRulePill(label: 'Silver', range: '0 - 499 pts'),
                      const SizedBox(width: 6),
                      _TierRulePill(
                        label: 'Gold',
                        range: '$_goldThreshold - 1,499',
                        highlighted: true,
                      ),
                      const SizedBox(width: 6),
                      _TierRulePill(
                        label: 'Platinum',
                        range: '$_platinumThreshold+ pts',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: TextField(
              key: const Key('admin_loyalty_search_field'),
              controller: _searchCtrl,
              onChanged: (val) =>
                  ref.read(adminLoyaltyQueryProvider.notifier).setSearch(val),
              decoration: InputDecoration(
                hintText: 'Search customers by name, email or phone',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AppColors.cardBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _TierChip(
                  key: const Key('loyalty_tier_chip_all'),
                  label: 'All Tiers',
                  selected: query.tier == null,
                  onTap: () =>
                      ref.read(adminLoyaltyQueryProvider.notifier).setTier(null),
                ),
                const SizedBox(width: 8),
                for (final tier in AdminLoyaltyTier.values) ...[
                  _TierChip(
                    key: Key('loyalty_tier_chip_${tier.name}'),
                    label: tier.label,
                    selected: query.tier == tier,
                    onTap: () => ref
                        .read(adminLoyaltyQueryProvider.notifier)
                        .setTier(tier),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: customersAsync.when(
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
                            ref.read(adminCustomersProvider.notifier).refresh(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (customers) {
                if (customers.isEmpty) {
                  return Center(
                    child: Text(
                      'No customers match the current filter.',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }
                final totalPoints = customers.fold<int>(
                  0,
                  (sum, c) => sum + c.loyaltyPoints,
                );
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(adminCustomersProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: customers.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _SummaryBanner(
                          customerCount: customers.length,
                          totalPoints: totalPoints,
                        );
                      }
                      final customer = customers[index - 1];
                      return _CustomerLoyaltyCard(
                        customer: customer,
                        onAdjust: () => _openAdjustModal(context, customer),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAdjustModal(
    BuildContext context,
    AdminCustomerSummary customer,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AdjustPointsSheet(
        customer: customer,
        onSubmit: (delta, reason) async {
          await ref.read(adminCustomersProvider.notifier).adjustPoints(
                userId: customer.userId,
                pointsDelta: delta,
                reason: reason,
              );
        },
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  final int customerCount;
  final int totalPoints;

  const _SummaryBanner({
    required this.customerCount,
    required this.totalPoints,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Customers',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$customerCount',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total WOW Points',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalPoints pts',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerLoyaltyCard extends StatelessWidget {
  final AdminCustomerSummary customer;
  final VoidCallback onAdjust;

  const _CustomerLoyaltyCard({
    required this.customer,
    required this.onAdjust,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        customer.fullName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        customer.loyaltyTier.label,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.goldMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${customer.phone} · ${customer.cityLocation}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${customer.loyaltyPoints} WOW Points',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            key: Key('adjust_points_${customer.userId}'),
            onPressed: onAdjust,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Adjust'),
          ),
        ],
      ),
    );
  }
}

class _TierChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TierChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.cardBackground,
      labelStyle: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }
}

class _AdjustPointsSheet extends StatefulWidget {
  final AdminCustomerSummary customer;
  final Future<void> Function(int delta, String reason) onSubmit;

  const _AdjustPointsSheet({
    required this.customer,
    required this.onSubmit,
  });

  @override
  State<_AdjustPointsSheet> createState() => _AdjustPointsSheetState();
}

class _AdjustPointsSheetState extends State<_AdjustPointsSheet> {
  final _deltaCtrl = TextEditingController(text: '50');
  final _reasonCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _deltaCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final delta = int.tryParse(_deltaCtrl.text.trim());
    if (delta == null || delta == 0 || _submitting) return;
    setState(() => _submitting = true);
    try {
      await widget.onSubmit(delta, _reasonCtrl.text.trim());
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
            'Adjust WOW Points · ${widget.customer.fullName}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Current Balance: ${widget.customer.loyaltyPoints} pts',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('points_delta_input'),
            controller: _deltaCtrl,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            decoration: const InputDecoration(
              labelText: 'Points Delta (e.g., 50 or -50)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('points_reason_input'),
            controller: _reasonCtrl,
            decoration: const InputDecoration(
              labelText: 'Reason (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              key: const Key('confirm_points_adjustment_button'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: _submitting ? null : _handleSave,
              child: const Text('Apply Adjustment'),
            ),
          ),
        ],
      ),
    );
  }
}

class _TierRulePill extends StatelessWidget {
  final String label;
  final String range;
  final bool highlighted;

  const _TierRulePill({
    required this.label,
    required this.range,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: highlighted
              ? const Color(0xFFFFF8EC)
              : const Color(0xFFF6F5F2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: highlighted ? AppColors.accent : const Color(0xFFECEAE4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: highlighted ? AppColors.goldMuted : AppColors.textPrimary,
              ),
            ),
            Text(
              range,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                color: AppColors.neutralSubtext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
