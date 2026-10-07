// Dosya: lib/features/auth/data/models/auth_response_dto.dart
// Amaç: Başarılı giriş ve kayıt sonrası backend'den dönen kimlik ve burç modeli.
// Backend bağı: POST /api/auth/register & POST /api/auth/login (bkz docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Başarılı kimlik doğrulama sonrası dönen veri gövdesi.
///
/// Backend DTO: AuthResponseDto v1
class AuthResponseDto {
  final String userId;
  final String token;
  final String sign;

  const AuthResponseDto({
    required this.userId,
    required this.token,
    required this.sign,
  });

  /// Backend JSON zarfının içindeki data alanını parse eder.
  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    return AuthResponseDto(
      userId: json['userId'] as String? ?? '',
      token: json['token'] as String? ?? '',
      // NEDEN: docs/api-contract.md gereği burç ismi küçük harf İngilizce gelir (örn: 'taurus').
      sign: (json['sign'] as String? ?? 'aries').toLowerCase(),
    );
  }
}
