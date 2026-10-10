// Dosya: test/auth_dto_test.dart
// Amaç: Auth DTO ve sözleşme modellerinin birim testleri.
// Backend bağı: docs/api-contract.md v2 (bölüm 1: Auth)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:luvinya/features/auth/data/models/auth_response_dto.dart';
import 'package:luvinya/features/auth/data/models/login_request_dto.dart';
import 'package:luvinya/features/auth/data/models/register_request_dto.dart';
import 'package:luvinya/features/auth/data/models/register_response_dto.dart';

void main() {
  group('Auth DTO Sözleşme Testleri', () {
    test('RegisterRequestDto backend alan adlarına (username/date) uymalı', () {
      const dto = RegisterRequestDto(
        username: 'merve.07',
        email: 'merve@mail.com',
        password: 'password123',
        birthDate: '2000/05/12',
        gender: 'female',
      );

      final json = dto.toJson();

      // NEDEN: Backend UserRegisterDTO'da 'name'/'birthDate' DEĞİL,
      // 'username' ve 'date' alanları bekler.
      expect(json['username'], 'merve.07');
      expect(json['email'], 'merve@mail.com');
      expect(json['password'], 'password123');
      expect(json['date'], '2000/05/12');
      expect(json.containsKey('name'), isFalse);
      expect(json.containsKey('birthDate'), isFalse);
    });

    test('RegisterRequestDto cinsiyeti backend enum sayısına çevirir', () {
      // NEDEN: Backend Gender enum'u sayısal (Erkek=1, Kadın=2, Belirtilmemiş=3)
      // ve string enum converter yok; string gönderilirse model bağlama 400 olur.
      const female = RegisterRequestDto(
        username: 'merve.07',
        email: 'm@x.com',
        password: '123456',
        birthDate: '2000/05/12',
        gender: 'female',
      );
      const male = RegisterRequestDto(
        username: 'ali.01',
        email: 'a@x.com',
        password: '123456',
        birthDate: '1999/01/01',
        gender: 'male',
      );
      const other = RegisterRequestDto(
        username: 'deniz.07',
        email: 'd@x.com',
        password: '123456',
        birthDate: '2001/02/02',
        gender: 'other',
      );

      expect(female.toJson()['gender'], 2);
      expect(male.toJson()['gender'], 1);
      expect(other.toJson()['gender'], 3);
    });

    test('LoginRequestDto username alanını göndermeli', () {
      const dto = LoginRequestDto(
        username: 'merve',
        password: 'password123',
      );

      final json = dto.toJson();

      // NEDEN: Backend girişi e-posta ile değil kullanıcı adıyla yapar.
      expect(json['username'], 'merve');
      expect(json['password'], 'password123');
      expect(json.containsKey('email'), isFalse);
    });

    test('AuthResponseDto token yanıtını parse etmeli (userId JWTten çıkar)', () {
      // NEDEN: Backend userId döndürmez; id token payload'ındaki nameid claim'idir.
      const payload = '{"nameid":"guid-1234","unique_name":"merve"}';
      final token = 'header.${_b64(payload)}.signature';

      final backendJson = {
        'message': 'Giriş işlemi başarıyla tamamlandı!',
        'accessToken': token,
        'refreshToken': 'refresh-token-string',
      };

      final response = AuthResponseDto.fromJson(backendJson);

      expect(response.message, 'Giriş işlemi başarıyla tamamlandı!');
      expect(response.accessToken, token);
      expect(response.refreshToken, 'refresh-token-string');
      expect(response.userId, 'guid-1234');
      expect(response.hasToken, isTrue);
    });

    test('AuthResponseDto bozuk token boş userId döner, patlamaz', () {
      final response = AuthResponseDto.fromJson(const {
        'message': 'ok',
        'accessToken': 'bozuk-token',
        'refreshToken': 'r',
      });

      expect(response.userId, isEmpty);
    });

    test('RegisterResponseDto mesaj ve debug kodunu parse eder', () {
      final response = RegisterResponseDto.fromJson(const {
        'message': 'Kayıt talebiniz alındı.',
        'verificationCodeDebug': '849201',
      });

      expect(response.message, 'Kayıt talebiniz alındı.');
      expect(response.verificationCodeDebug, '849201');
    });

    test('validateUsername formatı önden eler, benzersizliği backend denetler', () {
      // NEDEN: Benzersizlik sunucuda bilinir (KullaniciMusaitMi); istemci sadece
      // yazım kuralını eler, çakışma 400'ü repository gösterir.
      // NEDEN: Alt sınır sözleşmedeki `Username (min 2, unique)` ile aynıdır.
      expect(RegisterRequestDto.validateUsername(null), 'empty');
      expect(RegisterRequestDto.validateUsername('  '), 'empty');
      expect(RegisterRequestDto.validateUsername('a'), 'tooShort');
      expect(RegisterRequestDto.validateUsername('ab'), isNull);
      expect(
        RegisterRequestDto.validateUsername('merve ay'),
        'invalidChars',
      );
      expect(RegisterRequestDto.validateUsername('merve!'), 'invalidChars');
      expect(RegisterRequestDto.validateUsername('merve.07'), isNull);
      expect(RegisterRequestDto.validateUsername('  merve_07  '), isNull);
    });
  });
}

String _b64(String input) => base64Url.encode(utf8.encode(input));
