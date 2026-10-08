// Dosya: lib/features/auth/data/models/resend_code_request_dto.dart
// Amaç: E-posta doğrulama kodunu tekrar isteme isteği DTO modeli.
// Backend bağı: POST /api/auth/resend-code (bkz docs/api-contract.md Bölüm 1)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Doğrulama kodunu yeniden talep etmek için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: ResendCodeRequest v1
class ResendCodeRequestDto {
  final String email;

  const ResendCodeRequestDto({
    required this.email,
  });

  /// Backend JSON formatına dönüştürür.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
    };
  }

  /// JSON verisinden DTO oluşturur.
  factory ResendCodeRequestDto.fromJson(Map<String, dynamic> json) {
    return ResendCodeRequestDto(
      email: json['email'] as String? ?? '',
    );
  }
}
