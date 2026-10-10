// Dosya: lib/features/auth/data/datasources/auth_remote_datasource.dart
// Amaç: Dio üzerinden backend auth endpoint'lerine ağ istekleri atar.
// Backend bağı: POST /Auth/Register, /Auth/Login, /Auth/VerifyEmail (bkz docs/api-contract.md v2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
import '../../../../core/constants/api_paths.dart';
import '../models/auth_response_dto.dart';
import '../models/forgot_password_request_dto.dart';
import '../models/forgot_password_response_dto.dart';
import '../models/login_request_dto.dart';
import '../models/register_response_dto.dart';
import '../models/register_request_dto.dart';
import '../models/resend_code_request_dto.dart';
import '../models/reset_password_request_dto.dart';
import '../models/reset_password_response_dto.dart';
import '../models/verify_email_request_dto.dart';

/// Uzak backend sunucusuna HTTP istekleri atan veri kaynağı.
///
/// NEDEN: Backend standart {success, data, message} zarfı KULLANMAZ; her
/// endpoint kendi anonim gövdesini döner (bkz AuthController.cs). Bu yüzden
/// burada ham JSON doğrudan ilgili DTO'ya parse edilir. Hata yorumlaması
/// repository katmanında ApiErrorParser ile yapılır.
class AuthRemoteDatasource {
  final Dio _dio;

  AuthRemoteDatasource(this._dio);

  /// Kullanıcı kaydı isteği atar.
  ///
  /// 200'de [RegisterResponseDto] döner; token içermez, sadece onay mesajı.
  Future<RegisterResponseDto> register(RegisterRequestDto request) async {
    final response = await _dio.post(
      ApiPaths.register,
      data: request.toJson(),
    );
    return RegisterResponseDto.fromJson(_asMap(response.data));
  }

  /// Kullanıcı girişi isteği atar; başarıda token içeren yanıt döner.
  Future<AuthResponseDto> login(LoginRequestDto request) async {
    final response = await _dio.post(
      ApiPaths.login,
      data: request.toJson(),
    );
    return AuthResponseDto.fromJson(_asMap(response.data));
  }

  /// E-posta doğrulama kodu (OTP) kontrol isteği atar; başarıda token döner.
  Future<AuthResponseDto> verifyEmail(VerifyEmailRequestDto request) async {
    final response = await _dio.post(
      ApiPaths.verifyEmail,
      data: request.toJson(),
    );
    return AuthResponseDto.fromJson(_asMap(response.data));
  }

  /// Şifre sıfırlama kodu talebi atar.
  ///
  /// 200'de [ForgotPasswordResponseDto] döner; yanıttaki
  /// `verificationCodeDebug` alanı UI'da gösterilmez.
  Future<ForgotPasswordResponseDto> forgotPassword(
    ForgotPasswordRequestDto request,
  ) async {
    final response = await _dio.post(
      ApiPaths.forgotPassword,
      data: request.toJson(),
    );
    return ForgotPasswordResponseDto.fromJson(_asMap(response.data));
  }

  /// Yeni şifre belirleme isteği atar.
  ///
  /// 200'de [ResetPasswordResponseDto] döner.
  Future<ResetPasswordResponseDto> resetPassword(
    ResetPasswordRequestDto request,
  ) async {
    final response = await _dio.post(
      ApiPaths.resetPassword,
      data: request.toJson(),
    );
    return ResetPasswordResponseDto.fromJson(_asMap(response.data));
  }

  /// Doğrulama kodunu tekrar gönderme isteği atar.
  ///
  /// TODO(BACKEND): Backend'de bu uç nokta henüz yok; eklenene kadar istek
  /// 404 döner ve repository bunu kullanıcıya uygun mesaja çevirir.
  Future<void> resendVerificationCode(ResendCodeRequestDto request) async {
    await _dio.post(
      ApiPaths.resendVerificationCode,
      data: request.toJson(),
    );
  }

  /// Dio'nun farklı gövde tiplerini (Map / List) tek sözleşmeye çeker.
  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    // NEDEN: Beklenmedik gövde biçiminde parse hatası yerine boş obje döner;
    // eksik alanlar DTO'larda güvenli varsayılanlara düşer.
    return const {};
  }
}
