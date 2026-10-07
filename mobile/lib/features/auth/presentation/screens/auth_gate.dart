// Dosya: lib/features/auth/presentation/screens/auth_gate.dart
// Amaç: Kullanıcının oturum durumuna göre WelcomeScreen veya HomeScreen'e yönlendiren kapı (Gate).
// Backend bağı: JWT oturum kontrolü (docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../controllers/auth_controller.dart';
import '../widgets/line_art_moon.dart';
import '../widgets/minimal_button.dart';
import 'welcome_screen.dart';

/// Kimlik doğrulama durumunu dinleyen ve uygun ekranı gösteren yönlendirici.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return authState.when(
      loading: () => const _SplashScreen(),
      error: (_, __) => const WelcomeScreen(),
      data: (session) {
        if (session != null && session.isAuthenticated) {
          return _AuthenticatedHomeScreen(
            sign: session.sign,
            userName: session.name,
          );
        }
        return const WelcomeScreen();
      },
    );
  }
}

/// Uygulama ilk açılırken token kontrolü yapılırken gösterilen sakin splash ekranı.
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.linenBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const LineArtMoon(size: 48),
            const SizedBox(height: 16),
            Text('Luvinya', style: AppTypography.displayMedium),
            const SizedBox(height: 24),
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.sagePrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Oturum açıldıktan sonra gösterilen geçici ana ekran (Dashboard hazırlığı).
class _AuthenticatedHomeScreen extends ConsumerWidget {
  final String sign;
  final String? userName;

  const _AuthenticatedHomeScreen({
    required this.sign,
    this.userName,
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
                        userName != null ? 'Merhaba, $userName' : 'Hoş Geldin',
                        style: AppTypography.displayMedium,
                      ),
                      const LineArtMoon(size: 32),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bugün enerjin dengeli ve dingin.',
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
                          'GÜNEŞ BURCUN',
                          style: AppTypography.labelUppercase.copyWith(
                            color: AppColors.sagePrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sign.toUpperCase(),
                          style: AppTypography.displayMedium.copyWith(fontSize: 26),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Burç yorumları ve Yin-Yang enerji dengesi modülleri hazırlanıyor.',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Çıkış Yap Butonu
              MinimalButton(
                text: 'Oturumu Kapat',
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
