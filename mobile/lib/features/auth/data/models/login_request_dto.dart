// Dosya: lib/features/auth/data/models/login_request_dto.dart
// Amaç: Kullanıcı giriş isteği DTO modeli.
// Backend bağı: POST /Auth/Login (bkz docs/api-contract.md v2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Kullanıcı girişi için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: UserLoginDTO(username, password)
///
/// NEDEN: Backend girişi kullanıcı adıyla yapar; UserManager.GirisYap sadece
/// `Username` alanına bakar (e-posta ile eşleşme yok). Bu yüzden UI'da da
/// "Kullanıcı adı" alanı kullanılır.
class LoginRequestDto {
  final String username;
  final String password;

  const LoginRequestDto({
    required this.username,
    required this.password,
  });

  /// Backend JSON formatına dönüştürür.
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }
}
