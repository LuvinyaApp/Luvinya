// Dosya: lib/core/constants/api_paths.dart
// Amaç: API uç nokta yollarının merkezi sabitleri (Magic string önleme).
// Backend bağı: docs/api-contract.md (v1 MVP)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Backend API uç noktalarının sabit adresleri.
///
/// Tek doğruluk kaynağı: docs/api-contract.md
abstract final class ApiPaths {
  // NEDEN: Android emulator yerel makineye 10.0.2.2 IP adresi üzerinden erişir.
  static const String defaultBaseUrl = 'http://10.0.2.2:5000/api';

  /// Aktif base URL.
  ///
  /// NEDEN: learnings.md Gotcha 3 gereği fiziksel cihazda 10.0.2.2 çalışmaz.
  /// `--dart-define=API_BASE_URL=http://192.168.1.X:5000/api` ile ezilebilir.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );

  // Auth uç noktaları
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String verifyEmail = '/auth/verify-email';
  static const String resendVerificationCode = '/auth/resend-code';

  // Astroloji & Burç
  static const String dailyHoroscope = '/horoscope/daily';

  // Enerji Dengesi (Yin-Yang)
  static const String dailyEnergy = '/energy/today';

  // I Ching
  static const String ichingCast = '/iching/cast';

  // Yoga
  static const String yogaList = '/yoga/list';
}
