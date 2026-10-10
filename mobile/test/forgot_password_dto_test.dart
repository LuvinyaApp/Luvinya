// Dosya: test/forgot_password_dto_test.dart
// Amaç: Şifre sıfırlama DTO ve sözleşme modellerinin birim testleri.
// Backend bağı: docs/api-contract.md v3 (bölüm 1: ForgotPassword/ResetPassword)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_test/flutter_test.dart';
import 'package:luvinya/features/auth/data/models/forgot_password_request_dto.dart';
import 'package:luvinya/features/auth/data/models/forgot_password_response_dto.dart';
import 'package:luvinya/features/auth/data/models/reset_password_request_dto.dart';
import 'package:luvinya/features/auth/data/models/reset_password_response_dto.dart';

void main() {
  group('Şifre Sıfırlama DTO Sözleşme Testleri', () {
    test('ForgotPasswordRequestDto yalnızca email gönderir', () {
      const dto = ForgotPasswordRequestDto(email: 'merve@mail.com');

      final json = dto.toJson();

      expect(json['email'], 'merve@mail.com');
      expect(json.containsKey('code'), isFalse);
    });

    test('ResetPasswordRequestDto backend alan adlarına uyar', () {
      const dto = ResetPasswordRequestDto(
        email: 'merve@mail.com',
        code: '849201',
        newPassword: 'yeni123',
      );

      final json = dto.toJson();

      // NEDEN: C# ResetPasswordDTO(Email, Code, NewPassword) camelCase'e çevrilir.
      expect(json['email'], 'merve@mail.com');
      expect(json['code'], '849201');
      expect(json['newPassword'], 'yeni123');
    });

    test('ForgotPasswordResponseDto debug kodunu parse eder ama UI göstermez', () {
      final response = ForgotPasswordResponseDto.fromJson(const {
        'message': 'Şifre sıfırlama kodu e-posta adresinize gönderildi.',
        'verificationCodeDebug': '123456',
      });

      expect(response.message.toLowerCase(), contains('sıfırlama'));
      // NEDEN: Alan parse edilir (sözleşme uyumu) ancak ekrana basılmaz.
      expect(response.verificationCodeDebug, '123456');
    });

    test('ResetPasswordResponseDto mesajı parse eder', () {
      final response = ResetPasswordResponseDto.fromJson(const {
        'message': 'Şifreniz başarıyla güncellendi.',
      });

      expect(response.message, contains('güncellendi'));
    });
  });
}
