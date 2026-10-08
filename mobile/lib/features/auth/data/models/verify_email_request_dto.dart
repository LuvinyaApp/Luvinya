// Dosya: lib/features/auth/data/models/verify_email_request_dto.dart
// Amaç: E-posta doğrulama kodu (OTP) gönderim isteği DTO modeli.
// Backend bağı: POST /api/auth/verify-email (bkz docs/api-contract.md Bölüm 1)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// E-posta doğrulama kodu için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: VerifyEmailRequest v1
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

  /// JSON verisinden DTO oluşturur.
  factory VerifyEmailRequestDto.fromJson(Map<String, dynamic> json) {
    return VerifyEmailRequestDto(
      email: json['email'] as String? ?? '',
      code: json['code'] as String? ?? '',
    );
  }
}
