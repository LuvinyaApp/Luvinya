// Dosya: lib/core/theme/app_colors.dart
// Amaç: Luvinya uygulamasının Warm Ceramic & Sage Zen renk paleti belirteçleri.
// Backend bağı: Yok (UI Tasarım Sistemi).
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';

/// Luvinya uygulamasının minimalist ve dingin tasarım sistemi renkleri.
///
/// Alo Yoga, Aesop ve Kinfolk estetiğini yansıtan sıcak seramik, keten ve adaçayı tonları içerir.
abstract final class AppColors {
  // NEDEN: Sıcak keten zemin tonu, soğuk ve yapay beyazlar yerine dinlendirici bir spa/wellness hissi verir.
  static const Color linenBackground = Color(0xFFFAF8F5);

  // Kartlar ve yüzeyler için saf beyaz
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  // Birincil aksiyonlar için dingin mat adaçayı yeşili
  static const Color sagePrimary = Color(0xFF6E7E73);

  // Hover/Press durumları için bir tık koyu adaçayı
  static const Color sageDark = Color(0xFF5D6C62);

  // Yumuşak adaçayı arkaplan tonu (başarı ikonları ve rozetler için)
  static const Color sageSubtle = Color(0xFFEEF2EE);

  // NEDEN: Çiğ siyah yerine koyu espresso/antrasit tonu, editoryal dergi tipografisi oluşturur.
  static const Color textEspresso = Color(0xFF242220);

  // Açıklamalar ve etiketler için sıcak duman grisi
  static const Color textMuted = Color(0xFF736E67);

  // İnce 1px kenarlıklar için doğal taş/kum tonu
  static const Color borderSoft = Color(0xFFE8E4DC);

  // Hata durumları için yumuşak pişmiş toprak kırmızısı
  static const Color errorRed = Color(0xFFC85A5A);
}
