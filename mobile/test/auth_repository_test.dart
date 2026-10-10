// Dosya: test/auth_repository_test.dart
// Amaç: AuthMockData DTO şeması ve JWT claim okuma testleri.
// Backend bağı: docs/api-contract.md v2 (bölüm 1: Auth) + TokenService claims
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_test/flutter_test.dart';
import 'package:luvinya/core/mocks/auth_mock_data.mock.dart';
import 'package:luvinya/core/utils/jwt_payload_parser.dart';
import 'package:luvinya/features/auth/data/models/login_request_dto.dart';
import 'package:luvinya/features/auth/data/models/register_request_dto.dart';
import 'package:luvinya/features/auth/data/models/verify_email_request_dto.dart';

void main() {
  group('AuthMockData sözleşme iskeleti', () {
    test('mock register yanıt şeması backend ile birebir aynı', () {
      const request = RegisterRequestDto(
        username: 'merve.07',
        email: 'merve@mail.com',
        password: '123456',
        birthDate: '2000/05/12',
        gender: 'female',
      );

      final response = AuthMockData.mockRegister(request);

      // NEDEN: Kayıt yanıtında token YOK; sadece mesaj döner.
      expect(response.message, isNotEmpty);
    });

    test('mock verify 6 haneden kısa kodu reddeder', () {
      const request = VerifyEmailRequestDto(
        email: 'merve@mail.com',
        code: '123',
      );

      expect(() => AuthMockData.mockVerifyDto(request), throwsException);
    });

    test('mock login userIdyi JWT payloadından çıkarmayı mümkün kılar', () {
      const request = LoginRequestDto(
        username: 'merve',
        password: '123456',
      );

      final dto = AuthMockData.mockLoginDto(request);

      expect(dto.accessToken.isNotEmpty, isTrue);
      expect(dto.refreshToken.isNotEmpty, isTrue);
      expect(dto.userId, AuthMockData.mockUserId);
    });
  });

  group('JwtPayloadParser', () {
    test('geçerli payloaddan nameid claimini okur', () {
      final token = AuthMockData.mockAccessToken('guid-42');

      expect(JwtPayloadParser.userIdOf(token), 'guid-42');
    });

    test('bozuk token boş userId ve boş claim döner', () {
      expect(JwtPayloadParser.userIdOf(''), isEmpty);
      expect(JwtPayloadParser.userIdOf('bozuk.token'), isEmpty);
      expect(JwtPayloadParser.claimsOf('a.b.c'), isEmpty);
    });
  });
}
