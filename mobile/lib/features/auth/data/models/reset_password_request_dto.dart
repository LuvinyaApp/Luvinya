// Dosya: lib/features/auth/data/models/reset_password_request_dto.dart
// Amaç: Yeni şifre belirleme isteği DTO modeli (C# ResetPasswordDTO karşılığı).
// Backend bağı: POST /Auth/ResetPassword (bkz docs/api-contract.md v3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Şifre sıfırlama kodu + yeni şifre için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: ResetPasswordDTO(email, code, newPassword)
class ResetPasswordRequestDto {
  final String email;
  final String code;
  final String newPassword;

  const ResetPasswordRequestDto({
    required this.email,
    required this.code,
    required this.newPassword,
  });

  /// Backend JSON formatına dönüştürür.
  ///
  /// NEDEN: C# PascalCase (NewPassword) -> JSON camelCase (newPassword) çevrimi
  /// ASP.NET Core varsayılan sözleşmesine dayanır.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'code': code,
      'newPassword': newPassword,
    };
  }
}
