// Dosya: lib/features/auth/domain/repositories/auth_repository.dart
// Amaç: Kimlik doğrulama işlemleri için soyut repository sözleşmesi.
// Backend bağı: POST /Auth/Register, /Auth/Login, /Auth/VerifyEmail
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../entities/user_session.dart';
import '../../data/models/forgot_password_request_dto.dart';
import '../../data/models/login_request_dto.dart';
import '../../data/models/register_request_dto.dart';
import '../../data/models/resend_code_request_dto.dart';
import '../../data/models/reset_password_request_dto.dart';
import '../../data/models/verify_email_request_dto.dart';

/// Kimlik doğrulama repository arayüzü.
abstract interface class AuthRepository {
  /// Yeni kullanıcı kaydı açar.
  ///
  /// NEDEN: Kayıt yanıtında token yoktur; sadece doğrulama adımı başlatılmış
  /// olur. Başarılıysa değer döner, başarısızsa temiz mesajlı exception fırlatır.
  Future<void> register(RegisterRequestDto request);

  /// Mevcut kullanıcı ile giriş yapar ve [UserSession] döner.
  Future<UserSession> login(LoginRequestDto request);

  /// E-posta doğrulama kodu (OTP) kontrol eder ve oturum oluşturur.
  ///
  /// [username] kayıt ekranındaki unique kullanıcı adıdır; oturumda aynısı
  /// taşınır (backend ayrıca isim döndürmez).
  Future<UserSession> verifyEmail(VerifyEmailRequestDto request, {String? username});

  /// Şifre sıfırlama kodunu e-postaya gönderir.
  ///
  /// NEDEN: Başarılıysa değer döner; yanıttaki `verificationCodeDebug`
  /// UI'da gösterilmez (yalnızca backend Swagger testi içindir).
  Future<void> forgotPassword(ForgotPasswordRequestDto request);

  /// Doğrulama kodu ile yeni şifreyi kaydeder.
  Future<void> resetPassword(ResetPasswordRequestDto request);

  /// Doğrulama kodunu tekrar e-postaya gönderir.
  Future<void> resendVerificationCode(ResendCodeRequestDto request);

  /// Cihazda kayıtlı oturum olup olmadığını kontrol eder.
  Future<UserSession?> getActiveSession();

  /// Oturumu kapatır ve token'ı temizler.
  Future<void> logout();
}
