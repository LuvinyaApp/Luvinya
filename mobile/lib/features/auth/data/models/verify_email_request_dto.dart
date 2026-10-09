// Dosya: lib/features/auth/data/models/verify_email_request_dto.dart
// Amaç: E-posta doğrulama kodu (OTP) onay isteği DTO modeli.
// Backend bağı: POST /Auth/VerifyEmail (bkz docs/api-contract.md v2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// E-posta doğrulama kodu için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: VerifyEmailDTO(email, code)
class VerifyEmailRequestDto {
  final String email;
  final String code;

  const VerifyEmailRequestDto({
    required this.email,
    required this.code,
  });

  /// Backend JSON formatına dönüştürür.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'code': code,
    };
  }
}
