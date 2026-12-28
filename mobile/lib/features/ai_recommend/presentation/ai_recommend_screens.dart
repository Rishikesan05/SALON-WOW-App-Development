import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_images.dart';
import '../application/ai_recommend_providers.dart';
import '../data/ai_recommend_models.dart';

/// Screen 16 - Figma `16 Salon WOW Details.png` exact implementation:
/// Hero Carousel -> Salon WOW + 4.9 (184) -> Call/Directions/Share pills ->
/// About Our Studio (EST. 2019) -> Master Stylists portrait cards ->
/// Hours & Availability -> Amenities & Space 2x3 grid -> Sticky Black CTA bar.
class SalonDetailsScreen extends ConsumerStatefulWidget {
  const SalonDetailsScreen({super.key});

  @override
  ConsumerState<SalonDetailsScreen> createState() => _SalonDetailsScreenState();
}

class _SalonDetailsScreenState extends ConsumerState<SalonDetailsScreen> {
  final _pageController = PageController();
  int _photoIndex = 0;

  static const _studioPhotos = <String>[
    AppImages.salonInterior,
    AppImages.womenStyling,
    AppImages.menHaircut,
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _format12h(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length < 2) return hhmm;
    final h = int.tryParse(parts[0]) ?? 9;
    final m = parts[1].padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:$m $period';
  }

  @override
  Widget build(BuildContext context, ) {
    final details = ref.watch(salonDetailsProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Salon Details',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
          decoration: const BoxDecoration(
            color: AppColors.canvas,
            border: Border(top: BorderSide(color: Color(0xFFECEAE4))),
          ),
          child: SizedBox(
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => context.push('/booking/select-stylist'),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Book an Appointment',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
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
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 12),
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
              ? 'Pambahinna, Belihuloya'
              : salon.address;
          final weekdayHours =
              '${_format12h(salon.opensAt)} - ${_format12h(salon.closesAt)}';

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
            children: [
              // 1. Visual Hero Carousel with dots
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 224,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: _studioPhotos.length,
                        onPageChanged: (i) => setState(() => _photoIndex = i),
                        itemBuilder: (_, i) => Image.asset(
                          _studioPhotos[i],
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 12,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_studioPhotos.length, (i) {
                            final active = i == _photoIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: active ? 18 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.accent
                                    : Colors.white.withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Title + Rating Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          salon.name,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              salon.city,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                color: AppColors.neutralSubtext,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        ratingText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        ' (${salon.reviewCount})',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.neutralSubtext,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 3. Call / Directions / Share Quick Action Cards
              Row(
                children: [
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.call_outlined,
                      label: 'Call',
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
                    child: _ActionTile(
                      icon: Icons.near_me_outlined,
                      label: 'Directions',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: addressText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Location copied: $addressText'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.share_outlined,
                      label: 'Share',
                      onTap: () {
                        Clipboard.setData(
                          ClipboardData(
                            text: '${salon.name} - $addressText ($phoneText)',
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Salon details copied to share.'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 4. ABOUT OUR STUDIO Card
              _WhiteSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'ABOUT OUR STUDIO',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'EST. ${salon.establishedYear}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Salon WOW blends refined modern grooming with botanical care tailored for Sri Lanka\'s tropical climate. Located in Pambahinna, Belihuloya, our studio offers calm luxury styling, precision cuts, and restorative haircare therapies.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: AppColors.neutralSubtext,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 5. MASTER STYLISTS Card
              _WhiteSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MASTER STYLISTS',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      children: [
                        Expanded(
                          child: _MasterStylistCard(
                            imageAsset: AppImages.stylistMale,
                            name: 'Mr. Pubudu',
                            title: 'Master Stylist',
                            exp: '10 yrs exp',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _MasterStylistCard(
                            imageAsset: AppImages.stylistFemale,
                            name: 'Mrs. Pubudu',
                            title: 'Senior Stylist',
                            exp: '8 yrs exp',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 6. HOURS & AVAILABILITY Card
              _WhiteSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HOURS & AVAILABILITY',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (salon.openingHours.isNotEmpty)
                      ...salon.openingHours.entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Text(
                                e.key,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                e.value,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: AppColors.neutralSubtext,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      Row(
                        children: [
                          Text(
                            'Monday - Saturday',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            weekdayHours,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            'Sunday',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '9:00 AM - 5:00 PM',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: AppColors.neutralSubtext,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 7. AMENITIES & SPACE 2x3 Grid
              _WhiteSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AMENITIES & SPACE',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.15,
                      children: const [
                        _AmenityBox(
                          icon: Icons.chair_outlined,
                          label: 'Waiting\nLounge',
                        ),
                        _AmenityBox(
                          icon: Icons.spa_outlined,
                          label: 'Organic Care',
                        ),
                        _AmenityBox(
                          icon: Icons.local_parking_rounded,
                          label: 'Free Parking',
                        ),
                        _AmenityBox(
                          icon: Icons.wb_sunny_outlined,
                          label: 'Natural Light',
                        ),
                        _AmenityBox(
                          icon: Icons.checkroom_outlined,
                          label: 'Dressing Suite',
                        ),
                        _AmenityBox(
                          icon: Icons.wc_rounded,
                          label: 'Clean\nRestroom',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 8. STUDIO LOCATION Card
              _WhiteSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STUDIO LOCATION',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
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
                            Icons.location_on_outlined,
                            size: 18,
                            color: AppColors.goldMuted,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                addressText,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                phoneText,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.neutralSubtext,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: addressText));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Directions copied: $addressText'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.near_me_outlined, size: 14),
                          label: const Text(
                            'Get Directions',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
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

enum _AiFlowStep { intro, preview, analyzing, results, saved }

/// Screens 17–20 - Exact Figma 4-step AI Hair Recommendation wizard:
/// 17 AI Hair Recommendation -> 18 Photo Preview -> 19 Analyzing Photo ->
/// Recommendations -> 20 Saved to Gallery.
class AiRecommendScreen extends ConsumerStatefulWidget {
  const AiRecommendScreen({super.key});

  @override
  ConsumerState<AiRecommendScreen> createState() => _AiRecommendScreenState();
}

class _AiRecommendScreenState extends ConsumerState<AiRecommendScreen> {
  _AiFlowStep _step = _AiFlowStep.intro;
  String _faceShape = 'Oval';

  Future<void> _startAnalysis() async {
    setState(() => _step = _AiFlowStep.analyzing);
    await ref.read(aiAnalysisProvider.notifier).analyze(_faceShape);
    if (!mounted) return;
    final state = ref.read(aiAnalysisProvider);
    if (state.hasError) {
      setState(() => _step = _AiFlowStep.preview);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
    } else {
      setState(() => _step = _AiFlowStep.results);
    }
  }

  String _appBarTitle() {
    switch (_step) {
      case _AiFlowStep.intro:
        return 'AI Hair Recommendation';
      case _AiFlowStep.preview:
        return 'Photo Preview';
      case _AiFlowStep.analyzing:
        return 'Analyzing Photo';
      case _AiFlowStep.results:
        return 'Recommended Styles';
      case _AiFlowStep.saved:
        return 'Saved';
    }
  }

  @override
  Widget build(BuildContext context) {
    final credits = ref.watch(aiCreditsProvider);
    final analysis = ref.watch(aiAnalysisProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () {
            if (_step == _AiFlowStep.intro) {
              context.pop();
            } else {
              setState(() => _step = _AiFlowStep.intro);
            }
          },
        ),
        title: Text(
          _appBarTitle(),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: switch (_step) {
        _AiFlowStep.intro => _buildIntro(credits),
        _AiFlowStep.preview => _buildPreview(credits),
        _AiFlowStep.analyzing => _buildAnalyzing(),
        _AiFlowStep.results => _buildResults(analysis.valueOrNull ?? const []),
        _AiFlowStep.saved => _buildSaved(),
      },
    );
  }

  // Screen 17 — Exact Figma `17 AI Hair Recommendation.png`
  Widget _buildIntro(int credits) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              Text(
                'Get personalized hairstyle recommendations shaped by your unique facial features and profile photo.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  color: AppColors.neutralSubtext,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),

              // YOUR BALANCE White Card
              Container(
                key: const Key('ai_photo_preview'),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'YOUR BALANCE',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  color: AppColors.neutralSubtext,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$credits Credits',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: List.generate(
                            2,
                            (i) => Container(
                              margin: const EdgeInsets.only(left: 5),
                              width: 14,
                              height: 24,
                              decoration: BoxDecoration(
                                color: i < credits
                                    ? AppColors.accent
                                    : const Color(0xFFE5E3DD),
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Limit: 2 credits · 1 used per recommendation',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: AppColors.neutralSubtext,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              Text(
                'HOW IT WORKS',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: AppColors.neutralSubtext,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Column(
                  children: [
                    _StepItem(
                      number: '1',
                      title: 'Take or Upload a Photo',
                      subtitle:
                          'Natural lighting facing the camera with your facial silhouette clearly visible.',
                    ),
                    Divider(height: 26, color: Color(0xFFF0EFEA)),
                    _StepItem(
                      number: '2',
                      title: 'Generate Recommendations',
                      subtitle:
                          'Use 1 AI credit to receive tailored hairstyles and cut styles for your features.',
                    ),
                    Divider(height: 26, color: Color(0xFFF0EFEA)),
                    _StepItem(
                      number: '3',
                      title: 'Unlock More Credits',
                      subtitle:
                          'Book any salon service at Salon WOW to receive 2 additional AI credits.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () =>
                        setState(() => _step = _AiFlowStep.preview),
                    icon: const Icon(Icons.camera_alt_outlined, size: 19),
                    label: Text(
                      'Take a Photo',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: Color(0xFFE5E3DD)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () =>
                        setState(() => _step = _AiFlowStep.preview),
                    icon: const Icon(Icons.photo_library_outlined, size: 19),
                    label: Text(
                      'Choose from Gallery',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Screen 18 — Exact Figma `18 Photo Preview.png`
  Widget _buildPreview(int credits) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          'Check your photo before continuing.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            color: AppColors.neutralSubtext,
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          key: const Key('ai_photo_preview'),
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 0.85,
            child: Image.asset(
              AppImages.aiHairHero,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          children: ['Oval', 'Round', 'Square', 'Heart', 'Diamond']
              .map(
                (s) => ChoiceChip(
                  label: Text(s, style: const TextStyle(fontSize: 12)),
                  selected: _faceShape == s,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: _faceShape == s
                        ? Colors.white
                        : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _faceShape = s),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        Text(
          'Uses 1 of $credits credits',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: AppColors.neutralSubtext,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            key: const Key('ai_analyze_button'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _startAnalysis,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Continue',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: Color(0xFFE5E3DD)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => setState(() => _step = _AiFlowStep.intro),
            icon: const Icon(Icons.camera_alt_outlined, size: 18),
            label: Text(
              'Retake Photo',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Screen 19 — Exact Figma `19 Analyzing Photo.png`
  Widget _buildAnalyzing() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        children: [
          Container(
            width: 170,
            height: 170,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 18,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                AppImages.aiHairHero,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Analyzing your photo...',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Finding the best hairstyles for your face shape and hair texture.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              color: AppColors.neutralSubtext,
            ),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: const LinearProgressIndicator(
              value: 0.7,
              minHeight: 6,
              backgroundColor: Color(0xFFE8E6E0),
              valueColor: AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '70%',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.neutralSubtext,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                _AnalysisCheckRow(label: 'Face shape detected', done: true),
                SizedBox(height: 10),
                _AnalysisCheckRow(label: 'Hair texture matched', done: true),
                SizedBox(height: 10),
                _AnalysisCheckRow(label: 'Curating hairstyles...', done: false),
              ],
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 16,
                color: AppColors.goldMuted,
              ),
              const SizedBox(width: 6),
              Text(
                '1 AI credit using',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: AppColors.neutralSubtext,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResults(List<AiRecommendation> items) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        for (final item in items)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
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
                const SizedBox(height: 8),
                Text(
                  item.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.neutralSubtext,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.push('/services'),
                        child: const Text('Book Service'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        onPressed: () {
                          ref.read(savedStylesProvider.notifier).state = [
                            ...ref.read(savedStylesProvider),
                            item,
                          ];
                          setState(() => _step = _AiFlowStep.saved);
                        },
                        child: const Text('Save to Gallery'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Screen 20 — Exact Figma `20 Saved.png`
  Widget _buildSaved() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 0.85,
            child: Image.asset(
              AppImages.aiHairHero,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Saved to Gallery',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your hairstyle recommendation has been saved to your photos.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: AppColors.neutralSubtext,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              size: 16,
              color: AppColors.goldMuted,
            ),
            const SizedBox(width: 6),
            Text(
              '1 AI credit used',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: AppColors.neutralSubtext,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => context.go('/home'),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Back to Home',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _step = _AiFlowStep.intro),
            child: Text(
              'Generate another recommendation',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Standalone Saved Styles route (`/saved-styles`).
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
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Saved',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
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
                        size: 52, color: AppColors.neutralSubtext),
                    const SizedBox(height: 12),
                    Text(
                      'No saved styles yet',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: () => context.push('/ai-recommend'),
                      child: const Text('Generate Recommendation'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: styles.length,
              itemBuilder: (context, i) {
                final style = styles[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      style.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(style.description),
                    trailing: Text(
                      '${style.matchPercent}%',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        color: AppColors.goldMuted,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _WhiteSectionCard extends StatelessWidget {
  final Widget child;
  const _WhiteSectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: child,
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFECEAE4)),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppColors.accent),
              const SizedBox(height: 6),
              Text(
                label,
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
    );
  }
}

class _MasterStylistCard extends StatelessWidget {
  final String imageAsset;
  final String name;
  final String title;
  final String exp;

  const _MasterStylistCard({
    required this.imageAsset,
    required this.name,
    required this.title,
    required this.exp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F8F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFECEAE4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 0.92,
              child: Image.asset(imageAsset, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              color: AppColors.neutralSubtext,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFCEFD3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              exp,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: AppColors.goldMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmenityBox extends StatelessWidget {
  final IconData icon;
  final String label;

  const _AmenityBox({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F6F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: AppColors.accent),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;

  const _StepItem({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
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
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: AppColors.neutralSubtext,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AnalysisCheckRow extends StatelessWidget {
  final String label;
  final bool done;

  const _AnalysisCheckRow({required this.label, required this.done});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: done ? const Color(0xFFFCEFD3) : const Color(0xFFF3F2EE),
            shape: BoxShape.circle,
          ),
          child: Icon(
            done ? Icons.check_rounded : Icons.hourglass_top_rounded,
            size: 13,
            color: done ? AppColors.goldMuted : AppColors.neutralSubtext,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            fontWeight: done ? FontWeight.w600 : FontWeight.w500,
            color: done ? AppColors.textPrimary : AppColors.neutralSubtext,
          ),
        ),
      ],
    );
  }
}
