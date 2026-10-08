// Dosya: lib/features/auth/domain/repositories/auth_repository.dart
// Amaç: Kimlik doğrulama işlemleri için soyut repository sözleşmesi.
// Backend bağı: POST /api/auth/register ve POST /api/auth/login
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../entities/user_session.dart';
import '../../data/models/login_request_dto.dart';
import '../../data/models/register_request_dto.dart';
import '../../data/models/resend_code_request_dto.dart';
import '../../data/models/verify_email_request_dto.dart';

/// Kimlik doğrulama repository arayüzü.
abstract interface class AuthRepository {
  /// Yeni kullanıcı kaydı açar.
  Future<UserSession> register(RegisterRequestDto request);

  /// Mevcut kullanıcı ile giriş yapar.
  Future<UserSession> login(LoginRequestDto request);

  /// E-posta doğrulama kodu (OTP) kontrol eder ve oturum oluşturur.
  Future<UserSession> verifyEmail(VerifyEmailRequestDto request, {String? userName});

  /// Doğrulama kodunu tekrar e-postaya gönderir.
  Future<void> resendVerificationCode(ResendCodeRequestDto request);

  /// Cihazda kayıtlı oturum olup olmadığını kontrol eder.
  Future<UserSession?> getActiveSession();

  /// Oturumu kapatır ve token'ı temizler.
  Future<void> logout();
}

