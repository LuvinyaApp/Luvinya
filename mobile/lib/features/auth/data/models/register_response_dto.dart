// Dosya: lib/features/auth/data/models/register_response_dto.dart
// Amaç: Backend'den dönen kayıt yanıtını modellemek (Register yanıt şeması).
// Backend bağı: POST /Auth/Register (bkz docs/api-contract.md v2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Başarılı kayıt sonrası backend'in döndürdüğü gövde.
///
/// Backend DTO: anonim tip { Message, VerificationCodeDebug }
/// (bkz backend/WebAPI/Controllers/AuthController.cs Register).
///
/// NEDEN: Kayıt akışında token DÖNMEZ; kullanıcı e-postasına gelen 6 haneli
/// kodu VerifyEmail ile onayladıktan sonra token alır.
class RegisterResponseDto {
  final String message;

  /// Backend'in test için yanıtta döndürdüğü doğrulama kodu.
  ///
  /// NEDEN: Uygulamada ASLA gösterilmez ve saklanmaz (gizlilik); yalnızca
  /// backend geliştiricisinin manuel testi içindir. UI, kodu e-postadan bekler.
  final String verificationCodeDebug;

  const RegisterResponseDto({
    required this.message,
    this.verificationCodeDebug = '',
  });

  /// Backend yanıtını parse eder.
  factory RegisterResponseDto.fromJson(Map<String, dynamic> json) {
    return RegisterResponseDto(
      message: json['message'] as String? ?? '',
      verificationCodeDebug: json['verificationCodeDebug'] as String? ?? '',
    );
  }
}
