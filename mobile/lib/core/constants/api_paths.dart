// Dosya: lib/core/constants/api_paths.dart
// Amaç: API uç nokta yollarının merkezi sabitleri (Magic string önleme).
// Backend bağı: docs/api-contract.md (v2 - backend gerçekliğine göre senkron)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Backend API uç noktalarının sabit adresleri.
///
/// Tek doğruluk kaynağı: docs/api-contract.md
abstract final class ApiPaths {
  // NEDEN: Android emulator yerel makineye 10.0.2.2 IP adresi üzerinden erişir.
  // NEDEN: Backend'in launchSettings http profili port 5073'te dinliyor ve
  // route'larında /api prefix'i YOK (bkz backend/WebAPI/Properties/launchSettings.json,
  // backend/WebAPI/Controllers/AuthController.cs -> [Route("Auth")]).
  static const String defaultBaseUrl = 'http://10.0.2.2:5073';

  /// Aktif base URL.
  ///
  /// NEDEN: learnings.md Gotcha 3 gereği fiziksel cihazda 10.0.2.2 çalışmaz.
  /// `--dart-define=API_BASE_URL=http://192.168.1.X:5073` ile ezilebilir.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );

  // Auth uç noktaları (backend: WebAPI/Controllers/AuthController.cs)
  static const String register = '/Auth/Register';
  static const String login = '/Auth/Login';
  static const String verifyEmail = '/Auth/VerifyEmail';

  // Şifre sıfırlama uç noktaları (backend: AuthController ForgotPassword/ResetPassword).
  //
  // NEDEN: ForgotPassword Redis'te 10 dakikalık `reset:{email}` anahtarıyla kod
  // tutar, `sifre-sifirlama-kuyrugu` kuyruğuna yazar ve {message,
  // verificationCodeDebug} döner. ResetPassword kodu doğrulayıp şifreyi
  // günceller ve {message} döner.
  static const String forgotPassword = '/Auth/ForgotPassword';
  static const String resetPassword = '/Auth/ResetPassword';

  // NEDEN: Backend'de resend-code endpoint'i henüz YOK. Buton akışı korunuyor,
  // backend eklenene kadar istek 404 döner ve kullanıcıya uygun mesaj gösterilir.
  // TODO(BACKEND): AuthController'a ResendCode eklenince bu yol canlanacak.
  static const String resendVerificationCode = '/Auth/ResendCode';

  // Profil uç noktası (backend: WebAPI/Controllers/ProfileController.cs)
  static const String profile = '/Profile/BilgilerimiGetir';

  // TODO(BACKEND): Aşağıdaki modül endpoint'leri backend'de henüz mevcut değil.
  // Backend eklenince docs/api-contract.md ile birlikte güncellenecek.
  static const String dailyHoroscope = '/Horoscope/Daily';
  static const String dailyEnergy = '/Energy/Today';
  static const String ichingCast = '/Iching/Cast';
  static const String yogaList = '/Yoga/List';
}
