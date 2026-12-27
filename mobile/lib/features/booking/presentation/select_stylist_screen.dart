import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../onboarding/presentation/widgets/arrow_right_icon.dart';
import '../application/booking_draft_notifier.dart';
import '../application/stylist_providers.dart';
import '../data/stylist_model.dart';
import 'widgets/booking_step_header.dart';
import 'widgets/stylist_card.dart';
import 'widgets/stylist_state_views.dart';

/// Screen 16: Select Stylist screen scaffold for the multi-step booking flow.
class SelectStylistScreen extends ConsumerWidget {
  const SelectStylistScreen({super.key});

  void _continue(BuildContext context, Stylist selectedStylist) {
    context.push('/services', extra: selectedStylist);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stylistsAsync = ref.watch(activeStylistsProvider);
    final selectedStylist = ref.watch(bookingDraftProvider).stylist;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
          icon: const Icon(
            Icons.chevron_left_rounded,
            size: 26,
            color: AppColors.textPrimary,
          ),
        ),
        title: Text(
          'Select Stylist',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: BookingStepHeader(
                    currentStep: 1,
                    totalSteps: 4,
                    stepTitle: 'Choose your stylist',
                    stepSubtitle:
                        'Select an available Salon WOW stylist for your visit.',
                  ),
                ),
                Expanded(
                  child: stylistsAsync.when(
                    loading: () => const StylistLoadingList(),
                    error: (err, _) => StylistErrorState(
                      message: err.toString(),
                      onRetry: () => ref.invalidate(activeStylistsProvider),
                    ),
                    data: (stylists) {
                      if (stylists.isEmpty) {
                        return StylistEmptyState(
                          onRefresh: () =>
                              ref.invalidate(activeStylistsProvider),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount: stylists.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final stylist = stylists[index];
                          return StylistCard(
                            stylist: stylist,
                            isSelected:
                                selectedStylist?.stylistId == stylist.stylistId,
                            onTap: () => ref
                                .read(bookingDraftProvider.notifier)
                                .selectStylist(stylist),
                          );
                        },
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    border: const Border(
                      top: BorderSide(color: AppColors.divider),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: selectedStylist != null
                        ? AppColors.pureBlack
                        : AppColors.dotGray,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      key: const Key('select_stylist_continue_btn'),
                      onTap: selectedStylist != null
                          ? () => _continue(context, selectedStylist)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  selectedStylist != null
                                      ? 'Continue with ${selectedStylist.name}'
                                      : 'Continue',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const ArrowRightIcon(),
                            ],
                          ),
                        ),
                      ),
                    ),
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
