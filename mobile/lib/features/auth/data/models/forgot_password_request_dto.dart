// Dosya: lib/features/auth/data/models/forgot_password_request_dto.dart
// Amaç: Şifre sıfırlama kodu talebi DTO modeli (C# ForgotPasswordDTO karşılığı).
// Backend bağı: POST /Auth/ForgotPassword (bkz docs/api-contract.md v3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Şifre sıfırlama kodu için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: ForgotPasswordDTO(email)
class ForgotPasswordRequestDto {
  final String email;

  const ForgotPasswordRequestDto({required this.email});

  /// Backend JSON formatına dönüştürür.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
    };
  }
}
