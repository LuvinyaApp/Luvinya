// Dosya: lib/features/home/presentation/screens/home_screen.dart
// Amaç: Oturum sonrası geçici ana ekran (dashboard iskeleti, modüller hazır değil).
// Backend bağı: Yok (statik karşılama, içerik backend'den gelecek).
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/controllers/auth_provider.dart';
import '../../../auth/presentation/widgets/line_art_moon.dart';
import '../../../auth/presentation/widgets/minimal_button.dart';

/// Oturum açıldıktan sonra gösterilen geçici ana ekran.
///
/// NEDEN: AuthGate sadece yönlendirme yapar, dashboard UI ayrı feature'da
/// yaşar. Horoscope/Energy modülleri gelince bu ekran gerçek veriye bağlanacak.
// TODO(BACKEND): Horoscope + Energy endpoint'leri canlanınca statik metinler backend verisiyle değişecek.
class HomeScreen extends ConsumerWidget {
  // NEDEN: Backend henüz burç (sign) üretmediği için alan opsiyoneldir;
  // TODO(BACKEND) notunda horoscope modülü beklenmektedir.
  final String? sign;
  // NEDEN: Karşılamada gerçek isim değil, kayıttaki unique kullanıcı adı
  // gösterilir (her kişide tek olur, login ile aynı değerdir).
  final String? username;

  const HomeScreen({
    super.key,
    this.sign,
    this.username,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.linenBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Üst Karşılama
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        username != null
                            ? 'Merhaba, $username'
                            : AppStrings.homeGreetingFallback,
                        style: AppTypography.displayMedium,
                      ),
                      const LineArtMoon(size: 32),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.homeEnergyNote,
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: 24),

                  // Göksel Kart
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.homeSunSign,
                          style: AppTypography.labelUppercase.copyWith(
                            color: AppColors.sagePrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          // NEDEN: Backend sign verene kadar kartta yer tutucu
                          // gösterilir; boş string yazılmaz.
                          (sign != null && sign!.isNotEmpty)
                              ? sign!.toUpperCase()
                              : AppStrings.homeSunSignPending,
                          style: AppTypography.displayMedium
                              .copyWith(fontSize: 26),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppStrings.homeComingSoon,
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Çıkış Yap Butonu
              MinimalButton(
                text: AppStrings.logout,
                variant: MinimalButtonVariant.outlined,
                onPressed: () {
                  ref.read(authControllerProvider.notifier).logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
