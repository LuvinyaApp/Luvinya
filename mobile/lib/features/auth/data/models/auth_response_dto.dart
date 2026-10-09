// Dosya: lib/features/auth/data/models/auth_response_dto.dart
// Amaç: Backend'den dönen token zarfını modellemek (Login + VerifyEmail yanıt şeması).
// Backend bağı: POST /Auth/Login & POST /Auth/VerifyEmail (bkz docs/api-contract.md v2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../../../../core/utils/jwt_payload_parser.dart';

/// Başarılı giriş ve e-posta doğrulama sonrası backend'in döndürdüğü gövde.
///
/// Backend DTO: anonim tip { Message, AccessToken, RefreshToken }
/// (bkz backend/WebAPI/Controllers/AuthController.cs Login/VerifyEmail).
class AuthResponseDto {
  final String message;
  final String accessToken;
  final String refreshToken;

  const AuthResponseDto({
    required this.message,
    required this.accessToken,
    required this.refreshToken,
  });

  /// Backend yanıtını parse eder.
  ///
  /// NEDEN: Backend camelCase JSON kullanır (AccessToken -> accessToken).
  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    return AuthResponseDto(
      message: json['message'] as String? ?? '',
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
    );
  }

  /// Token payload'ındaki `nameid` claim'inden kullanıcı id alınır.
  ///
  /// NEDEN: Backend hiçbir yanıtta userId döndürmez; id yalnızca JWT içindedir.
  String get userId => JwtPayloadParser.userIdOf(accessToken);

  /// Access token'ın geçerli görünüp görünmediği (boş olmayan token).
  bool get hasToken => accessToken.isNotEmpty;

  // TODO(BACKEND): Refresh token üretiliyor ancak refresh endpoint'i yok;
  // access token 15 dk geçerli (TokenService.CreateToken Expires=15dk).
  // Refresh endpoint eklenince bu alan kalıcı oturum için kullanılacak.
}
