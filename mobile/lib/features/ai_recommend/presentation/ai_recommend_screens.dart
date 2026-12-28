import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_images.dart';
import '../application/ai_recommend_providers.dart';
import '../data/ai_recommend_models.dart';

/// Screen 16 - Salon WOW Details (Figma luxury studio showcase).
class SalonDetailsScreen extends ConsumerWidget {
  const SalonDetailsScreen({super.key});

  String _format12h(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length < 2) return hhmm;
    final h = int.tryParse(parts[0]) ?? 9;
    final m = parts[1].padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '${h12.toString().padLeft(2, '0')}:$m $period';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(salonDetailsProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Salon WOW Details',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: details.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.storefront_outlined,
                    size: 48, color: AppColors.textSecondary),
                const SizedBox(height: 12),
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  onPressed: () => ref.invalidate(salonDetailsProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (salon) {
          final ratingText = salon.rating.isEmpty ? '4.9' : salon.rating;
          final phoneText =
              salon.phone.isEmpty ? '+94 77 123 4567' : salon.phone;
          final addressText = salon.address.isEmpty
              ? 'Pambahinna, Belihuloya, Ratnapura'
              : salon.address;
          final hoursText = salon.openingHours.isNotEmpty
              ? salon.openingHours.entries
                  .map((e) => '${e.key}: ${e.value}')
                  .join('\n')
              : 'Mon – Sun · ${_format12h(salon.opensAt)} – ${_format12h(salon.closesAt)}';

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Hero Banner (real studio photography matching Figma Screen 16)
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 210,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        AppImages.salonInterior,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              Colors.black.withValues(alpha: 0.78),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 15,
                                        color: AppColors.accent,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '$ratingText (${salon.reviewCount} reviews)',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Est. ${salon.establishedYear}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              salon.name,
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${salon.city} · Unisex Luxury Grooming & Botanical Care',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Quick Actions Row
              Row(
                children: [
                  Expanded(
                    child: _QuickStudioAction(
                      icon: Icons.call_rounded,
                      label: 'Call Studio',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: phoneText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Phone copied: $phoneText')),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickStudioAction(
                      icon: Icons.directions_rounded,
                      label: 'Directions',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: addressText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Address copied: $addressText'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickStudioAction(
                      icon: Icons.calendar_month_rounded,
                      label: 'Book Now',
                      highlighted: true,
                      onTap: () => context.push('/booking/select-stylist'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Info Cards
              _StudioInfoCard(
                icon: Icons.schedule_rounded,
                title: 'Opening Hours',
                body: hoursText,
              ),
              const SizedBox(height: 10),
              _StudioInfoCard(
                icon: Icons.location_on_outlined,
                title: 'Location & Contact',
                body: '$addressText\n$phoneText',
              ),
              const SizedBox(height: 18),

              // Floor Stylists Section
              Text(
                'MASTER STYLIST FLOOR',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Expanded(
                    child: _StylistHighlightChip(
                      imageAsset: AppImages.stylistMale,
                      name: 'Mr. Pubudu',
                      role: 'Men\'s Grooming Lead',
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _StylistHighlightChip(
                      imageAsset: AppImages.stylistFemale,
                      name: 'Mrs. Pubudu',
                      role: 'Women\'s Styling & Care',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // AI Style CTA
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Hair Recommendation',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Discover cuts tailored to your face shape',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: () => context.push('/ai-recommend'),
                      child: const Text('Try AI'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Screens 17–19 - AI Hair Recommendation, Photo Preview & Analyzing State.
class AiRecommendScreen extends ConsumerStatefulWidget {
  const AiRecommendScreen({super.key});

  @override
  ConsumerState<AiRecommendScreen> createState() => _AiRecommendScreenState();
}

class _AiRecommendScreenState extends ConsumerState<AiRecommendScreen> {
  String _faceShape = 'Oval';
  String _hairTexture = 'Wavy';
  String? _selectedPhotoSource;
  final _prefCtrl = TextEditingController();

  @override
  void dispose() {
    _prefCtrl.dispose();
    super.dispose();
  }

  void _selectPhoto(String source) {
    setState(() => _selectedPhotoSource = source);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$source portrait ready for AI analysis.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final credits = ref.watch(aiCreditsProvider);
    final analysis = ref.watch(aiAnalysisProvider);
    final savedStyles = ref.watch(savedStylesProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'AI Hair Recommendation',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            key: const Key('ai_saved_styles_button'),
            tooltip: 'Saved Styles',
            onPressed: () => context.push('/saved-styles'),
            icon: Badge(
              isLabelVisible: savedStyles.isNotEmpty,
              label: Text('${savedStyles.length}'),
              child: const Icon(Icons.bookmark_border_rounded),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          // Credits Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$credits AI credits remaining',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Powered by Gemini Vision · No photos stored',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Screen 18: Photo Preview Card
          Container(
            key: const Key('ai_photo_preview'),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _selectedPhotoSource != null
                    ? AppColors.accent
                    : AppColors.divider,
                width: _selectedPhotoSource != null ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 168,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          AppImages.aiHairHero,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          color: Colors.black.withValues(
                            alpha: _selectedPhotoSource != null ? 0.42 : 0.62,
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _selectedPhotoSource != null
                                  ? Icons.face_retouching_natural_rounded
                                  : Icons.add_a_photo_outlined,
                              size: 42,
                              color: AppColors.accent,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _selectedPhotoSource != null
                                  ? '$_selectedPhotoSource Ready · $_faceShape Face'
                                  : 'Photo preview',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedPhotoSource != null
                                  ? 'Facial proportions aligned for analysis'
                                  : 'Select a selfie source or analyze by profile',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _selectPhoto('Camera Selfie'),
                        icon: const Icon(Icons.camera_alt_outlined, size: 17),
                        label: const Text('Camera'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _selectPhoto('Gallery Portrait'),
                        icon: const Icon(Icons.photo_library_outlined, size: 17),
                        label: const Text('Gallery'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Face Shape & Hair Texture Selectors
          Text(
            'Choose your face shape',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Oval', 'Round', 'Square', 'Heart', 'Diamond']
                .map((shape) {
              return ChoiceChip(
                label: Text(shape),
                selected: _faceShape == shape,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: _faceShape == shape
                      ? Colors.white
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _faceShape = shape),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            'Hair texture',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Straight', 'Wavy', 'Curly', 'Thick'].map((tex) {
              return ChoiceChip(
                label: Text(tex),
                selected: _hairTexture == tex,
                selectedColor: AppColors.secondary,
                onSelected: (_) => setState(() => _hairTexture = tex),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _prefCtrl,
            decoration: InputDecoration(
              hintText: 'Style preference (optional, e.g. low maintenance)',
              filled: true,
              fillColor: AppColors.cardBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Screen 19: Analyzing State / Results
          analysis.when(
            loading: () => Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  const CircularProgressIndicator(color: AppColors.goldMuted),
                  const SizedBox(height: 14),
                  Text(
                    'Analyzing photo...',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Matching $_faceShape geometry & $_hairTexture texture with Salon WOW services',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            error: (error, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    error.toString(),
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: () =>
                      ref.read(aiAnalysisProvider.notifier).analyze(
                            _faceShape,
                            hairTexture: _hairTexture,
                            preferences: _prefCtrl.text,
                          ),
                  child: const Text('Try Again'),
                ),
              ],
            ),
            data: (items) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (items.isEmpty)
                  FilledButton.icon(
                    key: const Key('ai_analyze_button'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () =>
                        ref.read(aiAnalysisProvider.notifier).analyze(
                              _faceShape,
                              hairTexture: _hairTexture,
                              preferences: _prefCtrl.text,
                            ),
                    icon: const Icon(Icons.auto_awesome_rounded,
                        color: AppColors.accent),
                    label: Text(
                      'Analyze photo',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recommended Styles',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.read(aiAnalysisProvider.notifier).reset(),
                        child: const Text('New Analysis'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final item in items)
                    _RecommendationCard(
                      item: item,
                      isSaved: savedStyles.any((s) => s.id == item.id),
                      onToggleSave: () {
                        final current = ref.read(savedStylesProvider);
                        final exists = current.any((s) => s.id == item.id);
                        ref.read(savedStylesProvider.notifier).state = exists
                            ? current.where((s) => s.id != item.id).toList()
                            : [...current, item];
                      },
                      onBook: () => context.push('/services'),
                    ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      final existingIds =
                          ref.read(savedStylesProvider).map((e) => e.id).toSet();
                      final toAdd =
                          items.where((i) => !existingIds.contains(i.id));
                      ref.read(savedStylesProvider.notifier).state = [
                        ...ref.read(savedStylesProvider),
                        ...toAdd,
                      ];
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Recommended styles saved!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                    label: const Text('Save recommended styles'),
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

/// Screen 20 - Saved AI Hairstyles.
class SavedStylesScreen extends ConsumerWidget {
  const SavedStylesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final styles = ref.watch(savedStylesProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Saved Styles',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: styles.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bookmark_border_rounded,
                        size: 56, color: AppColors.textSecondary),
                    const SizedBox(height: 12),
                    Text(
                      'No saved styles yet',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Run AI Hair Recommendation and bookmark looks you love.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: () => context.push('/ai-recommend'),
                      child: const Text('Explore AI Styles'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              itemCount: styles.length,
              itemBuilder: (context, index) {
                final style = styles[index];
                return _RecommendationCard(
                  item: style,
                  isSaved: true,
                  onToggleSave: () {
                    ref.read(savedStylesProvider.notifier).state = ref
                        .read(savedStylesProvider)
                        .where((s) => s.id != style.id)
                        .toList();
                  },
                  onBook: () => context.push('/services'),
                );
              },
            ),
    );
  }
}

class _QuickStudioAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  const _QuickStudioAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? AppColors.primary : AppColors.cardBackground,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlighted ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 20,
                color: highlighted ? AppColors.accent : AppColors.goldMuted,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: highlighted ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudioInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _StudioInfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppColors.goldMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.45,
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

class _StylistHighlightChip extends StatelessWidget {
  final String imageAsset;
  final String name;
  final String role;

  const _StylistHighlightChip({
    required this.imageAsset,
    required this.name,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          ClipOval(
            child: Image.asset(
              imageAsset,
              width: 38,
              height: 38,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textSecondary,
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

class _RecommendationCard extends StatelessWidget {
  final AiRecommendation item;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onBook;

  const _RecommendationCard({
    required this.item,
    required this.isSaved,
    required this.onToggleSave,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCEFD3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${item.matchPercent}% Match · ${item.faceShape}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.goldMuted,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onToggleSave,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved ? AppColors.goldMuted : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.description,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: onBook,
              icon: const Icon(Icons.calendar_today_rounded, size: 15),
              label: const Text('Book This Style'),
            ),
          ),
        ],
      ),
    );
  }
}
