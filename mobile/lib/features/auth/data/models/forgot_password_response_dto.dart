// Dosya: lib/features/auth/data/models/forgot_password_response_dto.dart
// Amaç: Şifre sıfırlama kodu talebi yanıtını modellemek.
// Backend bağı: POST /Auth/ForgotPassword (bkz docs/api-contract.md v3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Şifre sıfırlama kodu talebi sonrası backend'in döndürdüğü gövde.
///
/// Backend: anonim tip { Message, VerificationCodeDebug }
/// (bkz backend/WebAPI/Controllers/AuthController.cs ForgotPassword).
///
/// NEDEN: Yanıttaki kod yalnızca backend geliştiricisinin Swagger ile manuel
/// testi içindir; uygulamada ASLA gösterilmez ve saklanmaz. UI, kodu
/// kullanıcının e-postasından bekler.
class ForgotPasswordResponseDto {
  final String message;

  /// Backend'in test için yanıtta döndürdüğü sıfırlama kodu.
  ///
  /// NEDEN: Gizlilik gereği UI'da gösterilmez; yalnızca parse edilip yok
  /// sayılır (register yanıtındaki verificationCodeDebug ile aynı kural).
  final String verificationCodeDebug;

  const ForgotPasswordResponseDto({
    required this.message,
    this.verificationCodeDebug = '',
  });

  /// Backend yanıtını parse eder.
  factory ForgotPasswordResponseDto.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordResponseDto(
      message: json['message'] as String? ?? '',
      verificationCodeDebug: json['verificationCodeDebug'] as String? ?? '',
    );
  }
}
