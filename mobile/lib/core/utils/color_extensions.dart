// Dosya: lib/core/utils/color_extensions.dart
// Amaç: Backend'den gelen hex renkleri güvenli parse eden String extension.
// Backend bağı: DailyHoroscopeDto.luckyColor (bkz docs/api-contract.md Bölüm 2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';

/// Hex renk parse extension'ı.
///
/// NEDEN: Backend bazen `#E8B4B8`, bazen `E8B4B8` gönderir (learnings.md Gotcha 6).
/// Başında `#` olsun olmasın güvenle parse edilir, alfa kanalı eklenir.
extension HexColor on String {
  /// Hex string'i [Color] nesnesine çevirir.
  ///
  /// Geçersiz formatta [fallback] döner, exception fırlatmaz.
  Color toColor({Color fallback = Colors.grey}) {
    try {
      // NEDEN: `#` ve boşluklar temizlenir çünkü backend formatı tutarsız olabilir.
      final hex = replaceAll('#', '').trim();
      if (hex.length != 6 && hex.length != 8) return fallback;
      // NEDEN: 6 haneli hex'e opak alfa (FF) eklenir.
      final normalized = hex.length == 6 ? 'FF$hex' : hex;
      return Color(int.parse(normalized, radix: 16));
    } catch (_) {
      return fallback;
    }
  }
}
