// MOCK: sadece test ve backend kapalıyken geçici fallback, production'da kullanılmaz.
// Dosya: lib/core/mocks/auth_mock_data.mock.dart
// Amaç: Backend canlı değilken Auth akışını test etmeyi sağlayan sözleşme uyumlu sahte veriler.
// Backend bağı: docs/api-contract.md Bölüm 1 (canlıya geçince silinecek)
// Sahip: AI Agent. TODO(BACKEND): API canlanınca bu dosya + fallback bayrağı kaldırılacak.

import '../../features/auth/data/models/auth_response_dto.dart';
import '../../features/auth/data/models/login_request_dto.dart';
import '../../features/auth/data/models/register_request_dto.dart';
import '../../features/auth/data/models/verify_email_request_dto.dart';
import '../../features/auth/domain/entities/user_session.dart';

/// Sözleşmeye uygun sahte auth yanıtları.
///
/// NEDEN: Backend kapalıyken UI akışı (kayıt -> OTP -> giriş) cihazda test
/// edilebilsin diye gerçek DTO şekliyle sahte veri üretilir. Asla gerçek
/// içerik sanılmaz, sadece akış testi içindir.
abstract final class AuthMockData {
  static const mockUserId = 'mock-user-uuid-1234';
  static const mockVerifiedUserId = 'mock-verified-user-1234';

  /// Sahte kayıt yanıtı üretir (token kalıcı yazılmaz, OTP beklenir).
  static UserSession mockRegister(RegisterRequestDto request) {
    return UserSession(
      userId: mockUserId,
      token: 'mock.jwt.temp.token',
      sign: calculateSignFromBirthDate(request.birthDate),
      name: request.name,
    );
  }

  /// Sahte giriş yanıtı üretir.
  static AuthResponseDto mockLoginDto(LoginRequestDto request) {
    return const AuthResponseDto(
      userId: mockUserId,
      token: 'mock.jwt.token.eyJhbGciOiJIUzI1NiIsIn...',
      sign: 'taurus',
    );
  }

  /// Sahte OTP doğrulama yanıtı üretir.
  ///
  /// [request.code] 6 hane değilse exception fırlatır.
  static AuthResponseDto mockVerifyDto(VerifyEmailRequestDto request) {
    // NEDEN: Mock modunda da gerçek kural (6 hane) korunur, rastgele kod kabul edilmez.
    if (request.code.trim().length != 6) {
      throw Exception('Lütfen 6 haneli doğrulama kodunu eksiksiz girin.');
    }
    return const AuthResponseDto(
      userId: mockVerifiedUserId,
      token: 'mock.jwt.verified.token.eyJhbGciOiJIUzI1NiIsIn...',
      sign: 'taurus',
    );
  }

  /// Doğum tarihinden (YYYY/MM/DD) basit güneş burcu hesaplar.
  ///
  /// NEDEN: Sadece mock fallback içinde kullanılır. Gerçek burç hesabı
  /// backend'e aittir, canlıya geçince bu fonksiyon silinecek.
  static String calculateSignFromBirthDate(String birthDate) {
    try {
      final parts = birthDate.split('/');
      if (parts.length < 3) return 'taurus';
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);

      if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) return 'aries';
      if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) return 'taurus';
      if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) return 'gemini';
      if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) return 'cancer';
      if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) return 'leo';
      if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) return 'virgo';
      if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) return 'libra';
      if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) return 'scorpio';
      if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) {
        return 'sagittarius';
      }
      if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) {
        return 'capricorn';
      }
      if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) return 'aquarius';
      return 'pisces';
    } catch (_) {
      return 'taurus';
    }
  }
}
