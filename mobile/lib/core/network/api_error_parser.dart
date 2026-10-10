// Dosya: lib/core/network/api_error_parser.dart
// Amaç: Backend hata yanıtlarından kullanıcıya gösterilecek temiz mesajı çıkarmak.
// Backend bağı: docs/api-contract.md Bölüm 0 (Hata formatı) + AGENTS.md Madde 12.7
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'dart:convert';

import 'package:dio/dio.dart';

import '../constants/app_strings.dart';

/// Backend hata gövdesini Türkçe kullanıcı mesajına çeviren yardımcı.
///
/// NEDEN: Backend hataları standart zarf yerine düz metin döner
/// (örn: BadRequest("Bu e-posta adresi zaten sistemde kayıtlı!")).
/// Accept: application/json gönderildiği için gövde tırnaklı bir JSON string
/// literali olarak da gelebilir. Her iki durum da burada çözülür.
///
/// NEDEN (AGENTS.md Madde 12.7): Ağ/beklenmedik hatalarda kullanıcıya backend
/// detayı asla gösterilmez, sadece temiz mesaj gösterilir.
abstract final class ApiErrorParser {
  /// [error] nesnesinden kullanıcıya gösterilecek mesajı çıkarır.
  ///
  /// Her tür hata için çağrılabilir; DioException dışındakilerde genel mesaj döner.
  static String messageOf(Object error) {
    if (error is! DioException) return AppStrings.genericError;

    // Bağlantı hatası: sunucuya hiç ulaşılamadı (offline, kapalı sunucu vs).
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.unknown) {
      return AppStrings.noConnection;
    }

    final data = error.response?.data;
    if (data == null) return _fallback(error.response?.statusCode);

    // Backend düz string gövde döner; JSON string literal ise bir kez çözülür.
    if (data is String) {
      final decoded = _tryDecodeJsonString(data);
      final rawMessage = decoded ?? data;
      if (rawMessage.isNotEmpty) {
        return _mapKnownMessage(rawMessage);
      }
      return _fallback(error.response?.statusCode);
    }

    // İleride backend standart zarfa dönerse { message } da okunur.
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) return message;
    }

    return _fallback(error.response?.statusCode);
  }

  /// Bilinen backend hata metinlerini kullanıcıya dönük sabit metne çevirir.
  ///
  /// NEDEN: Benzersiz kullanıcı adı kuralı sunucuda denetlenir
  /// (`UserManager.KullaniciMusaitMi` 400 + "Bu kullanıcı adı daha önce
  /// alınmış..." döner). Backend cümlesi değişse bile kayıt ekranında hep
  /// aynı temiz mesaj gösterilir; diğer metinler aynen geçirilir.
  static String _mapKnownMessage(String rawMessage) {
    final lower = rawMessage.toLowerCase();
    // NEDEN: `toLowerCase` ile bakılır çünkü backend ünlem/rica eki gibi
    // küçük varyasyonlar gönderebilir ("deneyin!" vs "dene.").
    if (lower.contains('kullanıcı adı') && lower.contains('alınmış')) {
      return AppStrings.usernameTakenFallback;
    }
    return rawMessage;
  }

  /// HTTP durum koduna göre yedek mesaj üretir.
  static String _fallback(int? statusCode) {
    switch (statusCode) {
      case 429:
        return AppStrings.tooManyRequests;
      case 404:
        // TODO(BACKEND): resend-code ve modül endpoint'leri backend'e eklenince
        // kullanıcıya dönen bu genel mesaj yerine gerçek backend mesajı gelecek.
        return AppStrings.endpointNotAvailable;
      default:
        return AppStrings.genericError;
    }
  }

  /// `"mesaj"` şeklindeki tırnaklı JSON string literalini çözer.
  static String? _tryDecodeJsonString(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length < 2 ||
        !trimmed.startsWith('"') ||
        !trimmed.endsWith('"')) {
      return null;
    }
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is String && decoded.isNotEmpty) return decoded;
    } catch (_) {
      // NEDEN: Bozuk gövde yutulur, çağıran taraf yedek mesaja düşer.
    }
    return null;
  }
}
