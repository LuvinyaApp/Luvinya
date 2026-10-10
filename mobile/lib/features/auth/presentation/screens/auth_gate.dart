// Dosya: lib/features/auth/presentation/screens/auth_gate.dart
// Amaç: Kullanıcının oturum durumuna göre WelcomeScreen veya HomeScreen'e yönlendiren kapı (Gate).
// Backend bağı: JWT oturum kontrolü (docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../controllers/auth_provider.dart';
import '../widgets/line_art_moon.dart';
import 'welcome_screen.dart';

/// Kimlik doğrulama durumunu dinleyen ve uygun ekranı gösteren yönlendirici.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return authState.when(
      loading: () => const _SplashScreen(),
      error: (_, _) => const WelcomeScreen(),
      data: (session) {
        if (session != null && session.isAuthenticated) {
          // NEDEN: Backend henüz burç (sign) döndürmediği için alan opsiyonel
          // geçilir; TODO(BACKEND): horoscope modülü açıldığında burç zorunlu olacak.
          return HomeScreen(
            sign: session.sign,
            username: session.username,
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
            Text(AppStrings.appName, style: AppTypography.displayMedium),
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
