import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../application/ai_recommend_providers.dart';

class SalonDetailsScreen extends ConsumerWidget {
  const SalonDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(salonDetailsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Salon details'),
        backgroundColor: AppColors.canvas,
      ),
      body: details.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (salon) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.bottomLeft,
              padding: const EdgeInsets.all(20),
              child: Text(
                salon.name,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.star, color: AppColors.accent),
                title: Text(salon.rating.isEmpty ? 'Rated 4.9' : salon.rating),
                subtitle: const Text('Google rating'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.schedule_outlined),
                title: const Text('Opening hours'),
                subtitle: Text(
                  salon.openingHours.isEmpty
                      ? 'Mon-Sun · 9:00 AM - 8:00 PM'
                      : salon.openingHours.entries
                          .map((entry) => '${entry.key}: ${entry.value}')
                          .join('\n'),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: Text(salon.address.isEmpty ? 'Colombo, Sri Lanka' : salon.address),
                subtitle: Text(salon.phone),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.map_outlined),
              label: const Text('Open in Maps'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.push('/ai-recommend'),
              child: const Text('Try AI hair recommendation'),
            ),
          ],
        ),
      ),
    );
  }
}

class AiRecommendScreen extends ConsumerStatefulWidget {
  const AiRecommendScreen({super.key});

  @override
  ConsumerState<AiRecommendScreen> createState() => _AiRecommendScreenState();
}

class _AiRecommendScreenState extends ConsumerState<AiRecommendScreen> {
  String faceShape = 'Oval';

  @override
  Widget build(BuildContext context) {
    final credits = ref.watch(aiCreditsProvider);
    final analysis = ref.watch(aiAnalysisProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI hair recommendation'),
        backgroundColor: AppColors.canvas,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.accent),
                const SizedBox(width: 12),
                Text('$credits AI credits remaining',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                    )),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Choose your face shape',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['Oval', 'Round', 'Square', 'Heart', 'Diamond'].map((shape) {
              return ChoiceChip(
                label: Text(shape),
                selected: faceShape == shape,
                onSelected: (_) => setState(() => faceShape = shape),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Container(
            key: const Key('ai_photo_preview'),
            height: 220,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo_outlined, size: 52),
                SizedBox(height: 12),
                Text('Photo preview'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          analysis.when(
            loading: () => const Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Analyzing photo...'),
              ],
            ),
            error: (error, _) => Text(
              error.toString(),
              style: const TextStyle(color: AppColors.error),
            ),
            data: (items) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in items)
                  Card(
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Text(item.description),
                      trailing: Text('${item.matchPercent}%'),
                    ),
                  ),
                if (items.isNotEmpty)
                  FilledButton(
                    onPressed: () {
                      ref.read(savedStylesProvider.notifier).state = [
                        ...ref.read(savedStylesProvider),
                        ...items,
                      ];
                    },
                    child: const Text('Save recommended styles'),
                  ),
                if (items.isEmpty)
                  OutlinedButton(
                    key: const Key('ai_analyze_button'),
                    onPressed: () =>
                        ref.read(aiAnalysisProvider.notifier).analyze(faceShape),
                    child: const Text('Analyze photo'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SavedStylesScreen extends ConsumerWidget {
  const SavedStylesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final styles = ref.watch(savedStylesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved styles'),
        backgroundColor: AppColors.canvas,
      ),
      body: styles.isEmpty
          ? const Center(child: Text('No saved styles yet'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final style in styles)
                  Card(
                    child: ListTile(
                      title: Text(style.title),
                      subtitle: Text(style.description),
                      trailing: Text('${style.matchPercent}%'),
                    ),
                  ),
              ],
            ),
    );
  }
}
