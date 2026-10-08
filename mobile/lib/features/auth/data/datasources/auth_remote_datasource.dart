// Dosya: lib/features/auth/data/datasources/auth_remote_datasource.dart
// Amaç: Dio üzerinden backend auth endpoint'lerine ağ istekleri atar.
// Backend bağı: POST /api/auth/register & POST /api/auth/login (bkz docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/api_response.dart';
import '../models/auth_response_dto.dart';
import '../models/login_request_dto.dart';
import '../models/register_request_dto.dart';
import '../models/resend_code_request_dto.dart';
import '../models/verify_email_request_dto.dart';

/// Uzak backend sunucusuna HTTP istekleri atan veri kaynağı.
class AuthRemoteDatasource {
  final Dio _dio;

  AuthRemoteDatasource(this._dio);

  /// Kullanıcı kaydı isteği atar.
  Future<AuthResponseDto> register(RegisterRequestDto request) async {
    final response = await _dio.post(
      ApiPaths.register,
      data: request.toJson(),
    );

    final apiResponse = ApiResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) => AuthResponseDto.fromJson(data as Map<String, dynamic>),
    );

    if (apiResponse.success && apiResponse.data != null) {
      return apiResponse.data!;
    }

    throw Exception(apiResponse.message ?? 'Kayıt işlemi başarısız oldu.');
  }

  /// Kullanıcı girişi isteği atar.
  Future<AuthResponseDto> login(LoginRequestDto request) async {
    final response = await _dio.post(
      ApiPaths.login,
      data: request.toJson(),
    );

    final apiResponse = ApiResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) => AuthResponseDto.fromJson(data as Map<String, dynamic>),
    );

    if (apiResponse.success && apiResponse.data != null) {
      return apiResponse.data!;
    }

    throw Exception(apiResponse.message ?? 'Giriş işlemi başarısız oldu.');
  }

  /// E-posta doğrulama kodu (OTP) kontrol isteği atar.
  Future<AuthResponseDto> verifyEmail(VerifyEmailRequestDto request) async {
    final response = await _dio.post(
      ApiPaths.verifyEmail,
      data: request.toJson(),
    );

    final apiResponse = ApiResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) => AuthResponseDto.fromJson(data as Map<String, dynamic>),
    );

    if (apiResponse.success && apiResponse.data != null) {
      return apiResponse.data!;
    }

    throw Exception(apiResponse.message ?? 'E-posta doğrulama başarısız oldu.');
  }

  /// Doğrulama kodunu tekrar gönderme isteği atar.
  Future<void> resendVerificationCode(ResendCodeRequestDto request) async {
    final response = await _dio.post(
      ApiPaths.resendVerificationCode,
      data: request.toJson(),
    );

    final apiResponse = ApiResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) => data,
    );

    if (!apiResponse.success) {
      throw Exception(apiResponse.message ?? 'Kod tekrar gönderilemedi.');
    }
  }
}

