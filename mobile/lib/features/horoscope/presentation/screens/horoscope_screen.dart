// Dosya: lib/features/horoscope/presentation/screens/horoscope_screen.dart
// Amaç: Günlük burç yorumunu loading/error/empty state'leriyle gösteren ekran.
// Backend bağı: dailyHoroscopeProvider üzerinden GET /api/horoscope/daily (contract Bölüm 2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/color_extensions.dart';
import '../../../auth/presentation/widgets/minimal_button.dart';
import '../controllers/horoscope_provider.dart';

/// Günlük burç ekranı.
///
/// [sign] küçük harf İngilizce burç adıdır (örn: 'taurus').
// TODO(BACKEND): Backend endpoint'i canlanınca gerçek yorum akacak.
class HoroscopeScreen extends ConsumerWidget {
  final String sign;

  const HoroscopeScreen({super.key, required this.sign});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // NEDEN: build içinde reaktivite için ref.watch zorunludur (learnings.md Gotcha 7).
    final asyncHoroscope = ref.watch(dailyHoroscopeProvider(sign));

    return Scaffold(
      backgroundColor: AppColors.linenBackground,
      appBar: AppBar(
        title: Text(AppStrings.horoscopeTitle, style: AppTypography.displayMedium),
        backgroundColor: AppColors.linenBackground,
      ),
      body: asyncHoroscope.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorState(
          onRetry: () => ref.invalidate(dailyHoroscopeProvider(sign)),
        ),
        data: (dto) {
          if (dto.comment.isEmpty && dto.title.isEmpty) {
            return const Center(child: Text(AppStrings.horoscopeEmpty));
          }
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dto.title, style: AppTypography.displayMedium),
                  const SizedBox(height: 8),
                  Text(dto.comment, style: AppTypography.bodySmall),
                  const SizedBox(height: 16),
                  Text('${AppStrings.horoscopeScore}: ${dto.score}/100'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('${AppStrings.horoscopeLuckyColor}: ${dto.luckyColor}'),
                      const SizedBox(width: 8),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          // NEDEN: Hex parse # var/yok durumuna dayanıklıdır (Gotcha 6).
                          color: dto.luckyColor.toColor(),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('${AppStrings.horoscopeLuckyNumber}: ${dto.luckyNumber}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Hata durumu: dostane mesaj + tekrar dene.
///
/// NEDEN: Backend 500 detayı kullanıcıya gösterilmez, generic mesaj verilir.
class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(AppStrings.genericError),
            const SizedBox(height: 12),
            MinimalButton(
              text: AppStrings.retry,
              // NEDEN: Buton event'inde rebuild tetiklememek için read tercih edilir.
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
