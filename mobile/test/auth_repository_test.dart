// Dosya: test/auth_repository_test.dart
// Amaç: AuthRepository sözleşme ve mock fallback davranış iskeleti.
// Backend bağı: docs/api-contract.md Bölüm 1
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_test/flutter_test.dart';
import 'package:luvinya/core/mocks/auth_mock_data.mock.dart';
import 'package:luvinya/features/auth/data/models/login_request_dto.dart';
import 'package:luvinya/features/auth/data/models/register_request_dto.dart';
import 'package:luvinya/features/auth/data/models/verify_email_request_dto.dart';

void main() {
  group('AuthMockData sözleşme iskeleti', () {
    test('mock register doğum tarihinden burç üretir', () {
      const request = RegisterRequestDto(
        name: 'Merve',
        email: 'merve@mail.com',
        password: '123456',
        birthDate: '2000/05/12',
        gender: 'female',
      );

      final session = AuthMockData.mockRegister(request);

      expect(session.userId.isNotEmpty, isTrue);
      expect(session.sign, 'taurus');
    });

    test('mock verify 6 haneden kısa kodu reddeder', () {
      const request = VerifyEmailRequestDto(
        email: 'merve@mail.com',
        code: '123',
      );

      expect(() => AuthMockData.mockVerifyDto(request), throwsException);
    });

    test('mock login sözleşme DTO şeklini korur', () {
      const request = LoginRequestDto(
        email: 'merve@mail.com',
        password: '123456',
      );

      final dto = AuthMockData.mockLoginDto(request);

      expect(dto.userId.isNotEmpty, isTrue);
      expect(dto.token.isNotEmpty, isTrue);
    });
  });

  // TODO(AI): Dio MockAdapter ile AuthRemoteDatasource 401/400/500 mapping testleri eklenecek.
}
