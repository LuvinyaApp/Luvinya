// Dosya: lib/features/auth/presentation/screens/welcome_screen.dart
// Amaç: Uygulamanın ilk açılışındaki editoryal, dingin karşılama ekranı.
// Backend bağı: Yok (Statik karşılama ve yönlendirme arayüzü).
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../widgets/line_art_moon.dart';
import '../widgets/minimal_button.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Luvinya açılış karşılama ekranı.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.linenBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 12),

              // Logo & Başlık Alanı
              Column(
                children: [
                  const LineArtMoon(size: 44),
                  const SizedBox(height: 20),
                  Text(
                    AppStrings.welcomeTitle,
                    style: AppTypography.displayLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.welcomeSubtitle,
                    style: AppTypography.labelUppercase,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),

              // Manifesto / Alıntı Kartı
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderSoft),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textEspresso.withValues(alpha: 0.03),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      AppStrings.welcomeQuote,
                      style: AppTypography.quoteItalic,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: 28,
                      height: 1,
                      color: AppColors.sagePrimary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.welcomeModules,
                      style: AppTypography.labelUppercase.copyWith(
                        fontSize: 10,
                        letterSpacing: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // Eylem Butonları
              Column(
                children: [
                  MinimalButton(
                    text: AppStrings.startJourney,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  MinimalButton(
                    text: AppStrings.alreadyHaveAccount,
                    variant: MinimalButtonVariant.outlined,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
