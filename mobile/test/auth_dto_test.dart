// Dosya: test/auth_dto_test.dart
// Amaç: Auth DTO ve sözleşme modellerinin birim testleri.
// Backend bağı: docs/api-contract.md Bölüm 1
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_test/flutter_test.dart';
import 'package:luvinya/features/auth/data/models/auth_response_dto.dart';
import 'package:luvinya/features/auth/data/models/login_request_dto.dart';
import 'package:luvinya/features/auth/data/models/register_request_dto.dart';

void main() {
  group('Auth DTO Sözleşme Testleri', () {
    test('RegisterRequestDto JSON dönüşümü sözleşmeye tam uymalı', () {
      const dto = RegisterRequestDto(
        name: 'Merve',
        email: 'merve@mail.com',
        password: 'password123',
        birthDate: '2000-05-12',
        birthTime: '14:30',
        birthPlace: 'İstanbul',
      );

      final json = dto.toJson();

      expect(json['name'], 'Merve');
      expect(json['email'], 'merve@mail.com');
      expect(json['birthDate'], '2000-05-12');
      expect(json['birthTime'], '14:30');
      expect(json['birthPlace'], 'İstanbul');
    });

    test('LoginRequestDto JSON dönüşümü sözleşmeye tam uymalı', () {
      const dto = LoginRequestDto(
        email: 'merve@mail.com',
        password: 'password123',
      );

      final json = dto.toJson();

      expect(json['email'], 'merve@mail.com');
      expect(json['password'], 'password123');
    });

    test('AuthResponseDto backend yanıtını başarıyla parse etmeli', () {
      final backendJson = {
        'userId': 'guid-test-1234',
        'token': 'jwt.token.string',
        'sign': 'Taurus',
      };

      final response = AuthResponseDto.fromJson(backendJson);

      expect(response.userId, 'guid-test-1234');
      expect(response.token, 'jwt.token.string');
      // NEDEN: Burç adı sözleşme gereği küçük harfe çevrilir.
      expect(response.sign, 'taurus');
    });
  });
}
