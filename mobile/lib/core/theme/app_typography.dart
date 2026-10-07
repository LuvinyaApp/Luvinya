// Dosya: lib/core/theme/app_typography.dart
// Amaç: Luvinya uygulamasının editoryal ve minimalist tipografi stilleri.
// Backend bağı: Yok (UI Tasarım Sistemi).
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Editoryal serif ve net sans-serif tipografi stilleri.
abstract final class AppTypography {
  // NEDEN: Cormorant Garamond, Vogue ve Kinfolk tarzı editoryal asalet ve dinginlik sağlar.
  static TextStyle displayLarge = GoogleFonts.cormorantGaramond(
    fontSize: 36,
    fontWeight: FontWeight.w400,
    color: AppColors.textEspresso,
    letterSpacing: 0.5,
  );

  static TextStyle displayMedium = GoogleFonts.cormorantGaramond(
    fontSize: 28,
    fontWeight: FontWeight.w500,
    color: AppColors.textEspresso,
    letterSpacing: 0.3,
  );

  static TextStyle quoteItalic = GoogleFonts.cormorantGaramond(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    fontStyle: FontStyle.italic,
    color: AppColors.textEspresso,
    height: 1.4,
  );

  // NEDEN: Plus Jakarta Sans, form alanlarında ve butonlarda kusursuz okunabilirlik sunar.
  static TextStyle bodyLarge = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textEspresso,
  );

  static TextStyle bodyMedium = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textEspresso,
  );

  static TextStyle bodySmall = GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  static TextStyle labelUppercase = GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.textMuted,
    letterSpacing: 1.2,
  );

  static TextStyle buttonText = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.surfaceWhite,
    letterSpacing: 0.3,
  );
}
