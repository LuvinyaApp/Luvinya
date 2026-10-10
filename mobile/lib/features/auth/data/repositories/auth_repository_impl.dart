// Dosya: lib/features/auth/data/repositories/auth_repository_impl.dart
// Amaç: Auth işlemlerini yürüten, backend'e canlı bağlı repository uygulaması.
// Backend bağı: POST /Auth/Register, /Auth/Login, /Auth/VerifyEmail (docs/api-contract.md v2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
import '../../../../core/network/api_error_parser.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/utils/jwt_payload_parser.dart';
import '../../domain/entities/user_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_response_dto.dart';
import '../models/forgot_password_request_dto.dart';
import '../models/login_request_dto.dart';
import '../models/register_request_dto.dart';
import '../models/resend_code_request_dto.dart';
import '../models/reset_password_request_dto.dart';
import '../models/verify_email_request_dto.dart';

/// Kimlik doğrulama repository uygulaması.
///
/// NEDEN (AGENTS.md Madde 7): Backend canlıya bağlandığı için mock/fallback
/// üretimi production kodundan tamamen kaldırıldı. Ağ hataları yalnızca
/// kullanıcıya temiz bir mesaja çevrilir, sahte veri ASLA döndürülmez.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;
  final SecureStorageService storageService;

  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.storageService,
  });

  @override
  Future<void> register(RegisterRequestDto request) async {
    try {
      // NEDEN: Kayıt yanıtında token yoktur; sadece başarı/beğeni kontrolü
      // yapılır, ekrandaki OTP akışı zaten email ile yönlendirilir.
      final response = await remoteDatasource.register(request);
      if (response.message.isEmpty) {
        throw Exception('Kayıt işlemi tamamlanamadı, lütfen tekrar dene.');
      }
    } on DioException catch (dioError) {
      throw Exception(ApiErrorParser.messageOf(dioError));
    }
  }

  @override
  Future<UserSession> login(LoginRequestDto request) async {
    try {
      final response = await remoteDatasource.login(request);
      return await _persistSession(response);
    } on DioException catch (dioError) {
      throw Exception(ApiErrorParser.messageOf(dioError));
    }
  }

  @override
  Future<UserSession> verifyEmail(
    VerifyEmailRequestDto request, {
    String? username,
  }) async {
    try {
      final response = await remoteDatasource.verifyEmail(request);
      return await _persistSession(response, username: username);
    } on DioException catch (dioError) {
      throw Exception(ApiErrorParser.messageOf(dioError));
    }
  }

  @override
  Future<void> resendVerificationCode(ResendCodeRequestDto request) async {
    try {
      await remoteDatasource.resendVerificationCode(request);
    } on DioException catch (dioError) {
      throw Exception(ApiErrorParser.messageOf(dioError));
    }
  }

  @override
  Future<void> forgotPassword(ForgotPasswordRequestDto request) async {
    try {
      // NEDEN: Yanıttaki verificationCodeDebug parse edilir ama saklanmaz ve
      // gösterilmez; sadece mesajın boş olmadığı kontrol edilir.
      final response = await remoteDatasource.forgotPassword(request);
      if (response.message.isEmpty) {
        throw Exception('Şifre sıfırlama talebi tamamlanamadı, lütfen tekrar dene.');
      }
    } on DioException catch (dioError) {
      throw Exception(ApiErrorParser.messageOf(dioError));
    }
  }

  @override
  Future<void> resetPassword(ResetPasswordRequestDto request) async {
    try {
      final response = await remoteDatasource.resetPassword(request);
      if (response.message.isEmpty) {
        throw Exception('Şifre güncellenemedi, lütfen tekrar dene.');
      }
    } on DioException catch (dioError) {
      throw Exception(ApiErrorParser.messageOf(dioError));
    }
  }

  @override
  Future<UserSession?> getActiveSession() async {
    final token = await storageService.getToken();
    if (token == null || token.isEmpty) return null;

    final userId = await storageService.getUserId();
    final sign = await storageService.getUserSign();

    return UserSession(
      // NEDEN: userId saklanmamışsa JWT payload'ından yeniden çıkarılır;
      // backend userId'yi ayrıca döndürmez.
      userId: (userId != null && userId.isNotEmpty)
          ? userId
          : _userIdFromToken(token),
      token: token,
      sign: sign,
    );
  }

  @override
  Future<void> logout() async {
    await storageService.clearAuth();
  }

  /// Token ve kullanıcı bilgilerini cihazın güvenli hafızasına yazar.
  ///
  /// [username] kayıt ekranındaki unique kullanıcı adıdır; login ve karşılama
  /// metninde aynısı gösterilir (backend ayrıca isim döndürmez).
  Future<UserSession> _persistSession(
    AuthResponseDto dto, {
    String? username,
  }) async {
    final userId = dto.userId;

    await storageService.saveToken(dto.accessToken);
    // NEDEN: userId backend'den ayrı gelmez; JWT'ten çıkarılıp ayrıca saklanır
    // ki uygulama yeniden açıldığında token bozulmadan kimlik bilinsin.
    await storageService.saveUserMeta(userId: userId);
    // TODO(BACKEND): Backend sign (burç) üretene kadar boş bırakılır.
    // Horoscope modülü açıldığında burası güncellenecek.

    return UserSession(
      userId: userId,
      token: dto.accessToken,
      username: username,
    );
  }

  /// Token'dan kullanıcı id çıkarır (JWT payload -> nameid claim).
  String _userIdFromToken(String token) => JwtPayloadParser.userIdOf(token);
}
