// MOCK: sadece testlerde kullanılır, production kodunda asla çağrılmaz.
// Dosya: lib/core/mocks/auth_mock_data.mock.dart
// Amaç: Backend'e dokunmadan DTO parse ve akış testleri için sahte veri üretmek.
// Backend bağı: docs/api-contract.md v2 (yanıt şemaları ile birebir aynı)
// Sahip: AI Agent. Bu dosya yalnızca test/ altından import edilir.

import 'dart:convert';

import '../../features/auth/data/models/auth_response_dto.dart';
import '../../features/auth/data/models/login_request_dto.dart';
import '../../features/auth/data/models/register_response_dto.dart';
import '../../features/auth/data/models/register_request_dto.dart';
import '../../features/auth/data/models/verify_email_request_dto.dart';

/// Sözleşmeye uygun sahte auth yanıtları.
abstract final class AuthMockData {
  static const mockUserId = 'mock-user-uuid-1234';
  static const mockVerifiedUserId = 'mock-verified-user-1234';

  /// Gerçek JWT biçiminde (header.payload.signature) sahte access token üretir.
  ///
  /// NEDEN: AuthResponseDto.userId değeri token payload'ındaki `nameid`
  /// claim'inden çıkarılır; bu yüzden payload gerçekten decode edilebilir
  /// olmalıdır (JwtPayloadParser testleri bundan faydalanır).
  static String mockAccessToken(String userId) {
    final header = base64Url.encode(utf8.encode('{"alg":"HS512"}'));
    final payload = base64Url.encode(
      utf8.encode('{"nameid":"$userId","unique_name":"merve"}'),
    );
    return '$header.$payload.mock-signature';
  }

  /// Sahte kayıt yanıtı (backend'te token dönmez, sadece mesaj döner).
  static RegisterResponseDto mockRegister(RegisterRequestDto request) {
    return const RegisterResponseDto(
      message:
          'Kayıt talebiniz alındı. E-posta adresinize gönderilen doğrulama kodunu giriniz.',
    );
  }

  /// Sahte giriş yanıtı.
  static AuthResponseDto mockLoginDto(LoginRequestDto request) {
    return AuthResponseDto(
      message: 'Giriş işlemi başarıyla tamamlandı!',
      accessToken: mockAccessToken(mockUserId),
      refreshToken: 'mock.refresh.token',
    );
  }

  /// Sahte OTP doğrulama yanıtı.
  ///
  /// [request.code] 6 hane değilse exception fırlatır.
  static AuthResponseDto mockVerifyDto(VerifyEmailRequestDto request) {
    // NEDEN: Mockta da gerçek backend kuralı korunur (6 hane zorunlu).
    if (request.code.trim().length != 6) {
      throw Exception('Lütfen 6 haneli doğrulama kodunu eksiksiz girin.');
    }
    return AuthResponseDto(
      message: 'E-posta başarıyla doğrulandı, hesap aktif edildi!',
      accessToken: mockAccessToken(mockVerifiedUserId),
      refreshToken: 'mock.refresh.token',
    );
  }
}
