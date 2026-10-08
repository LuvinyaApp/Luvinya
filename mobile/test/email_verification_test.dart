// Dosya: test/email_verification_test.dart
// Amaç: E-posta doğrulama DTO'ları ve durum yöneticisi birim testleri.
// Backend bağı: docs/api-contract.md Bölüm 1 (POST /api/auth/verify-email & resend-code)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_test/flutter_test.dart';
import 'package:luvinya/features/auth/data/models/resend_code_request_dto.dart';
import 'package:luvinya/features/auth/data/models/verify_email_request_dto.dart';
import 'package:luvinya/features/auth/presentation/controllers/email_verification_controller.dart';

void main() {
  group('E-Posta Doğrulama DTO Sözleşme Testleri', () {
    test('VerifyEmailRequestDto JSON dönüşümü sözleşmeye tam uymalı', () {
      const dto = VerifyEmailRequestDto(
        email: 'merve@mail.com',
        code: '849201',
      );

      final json = dto.toJson();

      expect(json['email'], 'merve@mail.com');
      expect(json['code'], '849201');
    });

    test('VerifyEmailRequestDto JSON parse işlemi doğru çalışmalı', () {
      final json = {
        'email': 'merve@mail.com',
        'code': '123456',
      };

      final dto = VerifyEmailRequestDto.fromJson(json);

      expect(dto.email, 'merve@mail.com');
      expect(dto.code, '123456');
    });

    test('ResendCodeRequestDto JSON dönüşümü sözleşmeye tam uymalı', () {
      const dto = ResendCodeRequestDto(
        email: 'merve@mail.com',
      );

      final json = dto.toJson();

      expect(json['email'], 'merve@mail.com');
    });
  });

  group('EmailVerificationState Mantık Testleri', () {
    test('Kalan saniye 0 olduğunda ve işlem yokken canResend true dönmeli', () {
      const state = EmailVerificationState(
        remainingSeconds: 0,
        isResending: false,
        isLoading: false,
      );

      expect(state.canResend, isTrue);
    });

    test('Geri sayım devam ederken canResend false olmalı', () {
      const state = EmailVerificationState(
        remainingSeconds: 45,
        isResending: false,
        isLoading: false,
      );

      expect(state.canResend, isFalse);
    });

    test('İşlem yüklenirken canResend false olmalı', () {
      const state = EmailVerificationState(
        remainingSeconds: 0,
        isResending: true,
        isLoading: false,
      );

      expect(state.canResend, isFalse);
    });
  });
}
