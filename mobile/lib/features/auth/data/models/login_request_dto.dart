// Dosya: lib/features/auth/data/models/login_request_dto.dart
// Amaç: Kullanıcı giriş isteği DTO modeli.
// Backend bağı: POST /api/auth/login (bkz docs/api-contract.md Bölüm 1)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Kullanıcı girişi için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: LoginRequest v1
class LoginRequestDto {
  final String email;
  final String password;

  const LoginRequestDto({
    required this.email,
    required this.password,
  });

  /// Backend JSON formatına dönüştürür.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}
