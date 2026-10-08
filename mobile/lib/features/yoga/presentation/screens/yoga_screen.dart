// Dosya: lib/features/yoga/presentation/screens/yoga_screen.dart
// Amaç: Ruh haline göre yoga listesini filtre çipleriyle gösteren ekran.
// Backend bağı: yogaListProvider üzerinden GET /api/yoga/list (contract Bölüm 5)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/widgets/minimal_button.dart';
import '../controllers/yoga_provider.dart';

/// Yoga listesi ekranı.
// TODO(BACKEND): Backend endpoint'i canlanınca gerçek liste akacak.
class YogaScreen extends ConsumerStatefulWidget {
  const YogaScreen({super.key});

  @override
  ConsumerState<YogaScreen> createState() => _YogaScreenState();
}

class _YogaScreenState extends ConsumerState<YogaScreen> {
  // NEDEN: Sözleşmedeki 5 mood ile birebir aynı dizeler kullanılır.
  static const List<String> _moods = [
    'yorgun',
    'stresli',
    'mutlu',
    'dengesiz',
    'enerjik',
  ];
  String _selectedMood = 'yorgun';

  @override
  Widget build(BuildContext context) {
    final asyncList = ref.watch(yogaListProvider(_selectedMood));

    return Scaffold(
      backgroundColor: AppColors.linenBackground,
      appBar: AppBar(
        title: Text(AppStrings.yogaTitle, style: AppTypography.displayMedium),
        backgroundColor: AppColors.linenBackground,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final mood in _moods)
                    ChoiceChip(
                      label: Text(mood),
                      selected: _selectedMood == mood,
                      onSelected: (_) {
                        setState(() => _selectedMood = mood);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: asyncList.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(AppStrings.genericError),
                        const SizedBox(height: 12),
                        MinimalButton(
                          text: AppStrings.retry,
                          onPressed: () => ref.invalidate(
                            yogaListProvider(_selectedMood),
                          ),
                        ),
                      ],
                    ),
                  ),
                  data: (sessions) {
                    if (sessions.isEmpty) {
                      return const Center(
                        child: Text(AppStrings.yogaEmpty),
                      );
                    }
                    return ListView.separated(
                      itemCount: sessions.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final s = sessions[index];
                        // NEDEN: videoUrl boşsa play gösterilmez (contract kuralı).
                        final hasVideo = s.videoUrl.isNotEmpty;
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite,
                            borderRadius: BorderRadius.circular(16),
                            border:
                                Border.all(color: AppColors.borderSoft),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.title,
                                  style: AppTypography.displayMedium),
                              const SizedBox(height: 4),
                              Text(
                                '${s.durationMin} dk - ${s.level}',
                                style: AppTypography.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hasVideo ? s.videoUrl : AppStrings.yogaNoVideo,
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
