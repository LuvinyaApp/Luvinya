// Dosya: lib/features/energy/presentation/screens/energy_screen.dart
// Amaç: Yin-Yang enerji dengesini loading/error/empty ile gösteren ekran.
// Backend bağı: todayEnergyProvider üzerinden GET /api/energy/today (contract Bölüm 3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/widgets/minimal_button.dart';
import '../controllers/energy_provider.dart';

/// Enerji dengesi ekranı.
///
/// [userId] login sonrası alınan kendi kullanıcı kimliğidir.
// TODO(BACKEND): Backend endpoint'i canlanınca gerçek skorlar akacak.
// TODO(AI): Hive cache eklenince offline'da son veri + rozet gösterilecek.
class EnergyScreen extends ConsumerWidget {
  final String userId;

  const EnergyScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEnergy = ref.watch(todayEnergyProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.linenBackground,
      appBar: AppBar(
        title: Text(AppStrings.energyTitle, style: AppTypography.displayMedium),
        backgroundColor: AppColors.linenBackground,
      ),
      body: asyncEnergy.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(AppStrings.genericError),
                const SizedBox(height: 12),
                MinimalButton(
                  text: AppStrings.retry,
                  onPressed: () =>
                      ref.invalidate(todayEnergyProvider(userId)),
                ),
              ],
            ),
          ),
        ),
        data: (dto) {
          if (dto.oneri.isEmpty && dto.yin == 0 && dto.yang == 0) {
            return const Center(child: Text(AppStrings.energyEmpty));
          }
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${AppStrings.energyYin}: ${dto.yin}'),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    // NEDEN: Yin payı 0-1 aralığına normalize edilir.
                    value: (dto.yin / 100).clamp(0.0, 1.0),
                  ),
                  const SizedBox(height: 12),
                  Text('${AppStrings.energyYang}: ${dto.yang}'),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: (dto.yang / 100).clamp(0.0, 1.0),
                  ),
                  const SizedBox(height: 16),
                  Text(dto.tip, style: AppTypography.labelUppercase),
                  const SizedBox(height: 8),
                  Text(dto.oneri, style: AppTypography.bodySmall),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
