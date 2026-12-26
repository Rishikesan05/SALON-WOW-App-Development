import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../data/schedule_block_models.dart';

String _two(int n) => n.toString().padLeft(2, '0');

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatScheduleDate(DateTime dt) =>
    '${dt.day} ${_months[dt.month - 1]} ${dt.year}';

String formatScheduleTime(DateTime dt) {
  final hour24 = dt.hour;
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final period = hour24 >= 12 ? 'PM' : 'AM';
  return '${_two(hour12)}:${_two(dt.minute)} $period';
}

/// `Thu, 24 Sep 2026 · 09:00 AM – 08:00 PM` or whole-day span.
String formatScheduleRange(ScheduleBlock block) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final start = block.startTime;
  final end = block.endTime;
  final sameDay = start.year == end.year &&
      start.month == end.month &&
      start.day == end.day;

  final dayLabel = '${weekdays[start.weekday - 1]}, ${formatScheduleDate(start)}';
  if (block.isFullDay) {
    if (sameDay) return '$dayLabel · Whole day';
    return '$dayLabel – ${formatScheduleDate(end)} · Whole day';
  }
  if (sameDay) {
    return '$dayLabel · ${formatScheduleTime(start)} – ${formatScheduleTime(end)}';
  }
  return '${formatScheduleDate(start)} – ${formatScheduleDate(end)}';
}

class ScheduleTypeBadge extends StatelessWidget {
  final ScheduleBlockType type;

  const ScheduleTypeBadge({super.key, required this.type});

  Color _bg() {
    switch (type) {
      case ScheduleBlockType.holiday:
        return AppColors.errorContainer;
      case ScheduleBlockType.maintenance:
        return AppColors.secondary;
      case ScheduleBlockType.training:
        return AppColors.accent.withValues(alpha: 0.18);
      case ScheduleBlockType.personal:
        return AppColors.secondary;
    }
  }

  Color _fg() {
    switch (type) {
      case ScheduleBlockType.holiday:
        return AppColors.onErrorContainer;
      case ScheduleBlockType.maintenance:
        return AppColors.textPrimary;
      case ScheduleBlockType.training:
        return AppColors.goldMuted;
      case ScheduleBlockType.personal:
        return AppColors.neutralSubtext;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _bg(),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        type.label,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _fg(),
        ),
      ),
    );
  }
}

/// Admin card for a single schedule block with an `Unblock` action.
class ScheduleBlockCard extends StatelessWidget {
  final ScheduleBlock block;
  final VoidCallback? onUnblock;
  final bool busy;

  const ScheduleBlockCard({
    super.key,
    required this.block,
    this.onUnblock,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final note = block.note;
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
              Expanded(
                child: Text(
                  block.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ScheduleTypeBadge(type: block.type),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            formatScheduleRange(block),
            style: AppTextStyles.caption.copyWith(
              fontSize: 12,
              color: AppColors.neutralSubtext,
            ),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.neutralSubtext,
                height: 1.35,
              ),
            ),
          ],
          if (block.stylistName != null && block.stylistName!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 13,
                  color: AppColors.neutralSubtext,
                ),
                const SizedBox(width: 4),
                Text(
                  block.stylistName!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.neutralSubtext,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: block.isActive
                      ? AppColors.success.withValues(alpha: 0.14)
                      : AppColors.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  block.isActive ? 'Active' : 'Past',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: block.isActive
                        ? AppColors.success
                        : AppColors.neutralSubtext,
                  ),
                ),
              ),
              const Spacer(),
              if (busy)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                TextButton(
                  key: Key('schedule_unblock_${block.blockId}'),
                  onPressed: onUnblock,
                  child: const Text('Unblock'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Filter chips for the admin block schedule type filter.
class ScheduleTypeChips extends StatelessWidget {
  final ScheduleBlockType? selected;
  final ValueChanged<ScheduleBlockType?> onSelected;

  const ScheduleTypeChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final options = <ScheduleBlockType?>[null, ...ScheduleBlockType.values];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final type = options[index];
          final isSelected = selected == type;
          final label = type?.label ?? 'All';
          return Material(
            color: isSelected ? AppColors.primary : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              key: Key('schedule_type_chip_$label'),
              onTap: () => onSelected(type),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.divider,
                  ),
                ),
                child: Text(
                  label,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.cardBackground
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ScheduleEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onAdd;
  final VoidCallback? onClearFilters;

  const ScheduleEmptyState({
    super.key,
    required this.message,
    this.onAdd,
    this.onClearFilters,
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
                Icons.event_busy_rounded,
                size: 28,
                color: AppColors.goldMuted,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No schedule blocks',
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
                    child: const Text('Block New Schedule'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ScheduleErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ScheduleErrorState({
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
              'Unable to load schedule blocks',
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

class ScheduleListLoading extends StatelessWidget {
  final int itemCount;

  const ScheduleListLoading({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        height: 120,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
      ),
    );
  }
}

/// Result returned by the block creation form sheet.
class ScheduleBlockFormData {
  final ScheduleBlockType type;
  final String title;
  final String? note;
  final DateTime startTime;
  final DateTime endTime;
  final bool isFullDay;

  const ScheduleBlockFormData({
    required this.type,
    required this.title,
    this.note,
    required this.startTime,
    required this.endTime,
    required this.isFullDay,
  });
}

/// Modal bottom sheet for creating a new schedule block.
class ScheduleBlockFormSheet extends StatefulWidget {
  const ScheduleBlockFormSheet({super.key});

  static Future<ScheduleBlockFormData?> show(BuildContext context) {
    return showModalBottomSheet<ScheduleBlockFormData>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const ScheduleBlockFormSheet(),
    );
  }

  @override
  State<ScheduleBlockFormSheet> createState() => _ScheduleBlockFormSheetState();
}

class _ScheduleBlockFormSheetState extends State<ScheduleBlockFormSheet> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _reasonController = TextEditingController();

  ScheduleBlockType _type = ScheduleBlockType.maintenance;
  bool _dateSpan = false;
  bool _isFullDay = true;
  late DateTime _startDate;
  late DateTime _endDate;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = _startDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) _endDate = _startDate;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final DateTime start;
    final DateTime end;
    if (_isFullDay) {
      start = DateTime(
        _startDate.year,
        _startDate.month,
        _startDate.day,
      );
      end = DateTime(
        _endDate.year,
        _endDate.month,
        _endDate.day,
        23,
        59,
        59,
      );
    } else {
      start = DateTime(
        _startDate.year,
        _startDate.month,
        _startDate.day,
        _startTime.hour,
        _startTime.minute,
      );
      end = DateTime(
        (_dateSpan ? _endDate : _startDate).year,
        (_dateSpan ? _endDate : _startDate).month,
        (_dateSpan ? _endDate : _startDate).day,
        _endTime.hour,
        _endTime.minute,
      );
    }

    if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be after start time.'),
        ),
      );
      return;
    }

    final note = _reasonController.text.trim();
    final prefixed = note.isEmpty
        ? '[${_type.label}]'
        : '[${_type.label}] $note';

    Navigator.of(context).pop(
      ScheduleBlockFormData(
        type: _type,
        title: _titleController.text.trim(),
        note: prefixed,
        startTime: start,
        endTime: end,
        isFullDay: _isFullDay,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              const Text('Block New Schedule', style: AppTextStyles.heading2),
              const SizedBox(height: 14),
              const Text('Restriction Type', style: AppTextStyles.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ScheduleBlockType.values.map((t) {
                  return ChoiceChip(
                    key: Key('schedule_form_type_${t.label}'),
                    label: Text(t.label),
                    selected: _type == t,
                    onSelected: (_) => setState(() => _type = t),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('schedule_title_field'),
                controller: _titleController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Christmas Day closure',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 6),
              TextFormField(
                key: const Key('schedule_reason_field'),
                controller: _reasonController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Internal note',
                  hintText: 'e.g. Electrical rewiring in salon',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Date Scope', style: AppTextStyles.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    key: const Key('schedule_scope_single'),
                    label: const Text('Single Date'),
                    selected: !_dateSpan,
                    onSelected: (_) => setState(() => _dateSpan = false),
                  ),
                  ChoiceChip(
                    key: const Key('schedule_scope_span'),
                    label: const Text('Date Span'),
                    selected: _dateSpan,
                    onSelected: (_) => setState(() => _dateSpan = true),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('schedule_start_date_field'),
                      onPressed: () => _pickDate(isStart: true),
                      icon: const Icon(Icons.calendar_today_outlined, size: 16),
                      label: Text(formatScheduleDate(_startDate)),
                    ),
                  ),
                  if (_dateSpan) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('schedule_end_date_field'),
                        onPressed: () => _pickDate(isStart: false),
                        icon: const Icon(Icons.calendar_today_outlined, size: 16),
                        label: Text(formatScheduleDate(_endDate)),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              SwitchListTile.adaptive(
                key: const Key('schedule_full_day_switch'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Full Day', style: AppTextStyles.label),
                value: _isFullDay,
                onChanged: (v) => setState(() => _isFullDay = v),
              ),
              if (!_isFullDay) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('schedule_start_time_field'),
                        onPressed: () => _pickTime(isStart: true),
                        icon: const Icon(Icons.access_time_rounded, size: 16),
                        label: Text(_startTime.format(context)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('schedule_end_time_field'),
                        onPressed: () => _pickTime(isStart: false),
                        icon: const Icon(Icons.access_time_rounded, size: 16),
                        label: Text(_endTime.format(context)),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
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
                      key: const Key('schedule_submit_button'),
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.cardBackground,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Confirm Schedule Block'),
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