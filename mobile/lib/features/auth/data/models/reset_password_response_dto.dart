// Dosya: lib/features/auth/data/models/reset_password_response_dto.dart
// Amaç: Yeni şifre belirleme yanıtını modellemek.
// Backend bağı: POST /Auth/ResetPassword (bkz docs/api-contract.md v3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Şifre güncelleme sonrası backend'in döndürdüğü gövde.
///
/// Backend: anonim tip { Message }
/// (bkz backend/WebAPI/Controllers/AuthController.cs ResetPassword).
class ResetPasswordResponseDto {
  final String message;

  const ResetPasswordResponseDto({required this.message});

  /// Backend yanıtını parse eder.
  factory ResetPasswordResponseDto.fromJson(Map<String, dynamic> json) {
    return ResetPasswordResponseDto(
      message: json['message'] as String? ?? '',
    );
  }
}
