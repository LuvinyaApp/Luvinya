// Dosya: lib/features/auth/data/repositories/auth_repository_impl.dart
// Amaç: Auth işlemlerini yürüten, hem canlı API hem de offline/mock modunu destekleyen repository.
// Backend bağı: POST /api/auth/register & POST /api/auth/login (docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/mocks/auth_mock_data.mock.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_response_dto.dart';
import '../models/login_request_dto.dart';
import '../models/register_request_dto.dart';
import '../models/resend_code_request_dto.dart';
import '../models/verify_email_request_dto.dart';

/// Kimlik doğrulama repository uygulaması.
///
/// NEDEN: Backend henüz yerelde veya sunucuda aktif değilken uygulamanın test
/// edilebilmesi için 'Contract-Ready Mock Fallback' deseni uygulanmıştır.
/// Sahte veri üretimi [AuthMockData] içinde izole edilmiştir.
/// NEDEN: E-posta doğrulama backend'de henüz yok, kayıt akışı doğrulamasız
/// doğrudan oturum açar (EmailVerificationScreen devre dışı).
/// TODO(BACKEND): API canlanınca enableMockFallback varsayılanı false yapılıp mock dosyası silinecek.
/// TODO(BACKEND): verify-email/resend-code backend'e eklenince OTP adımı geri getirilecek.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;
  final SecureStorageService storageService;

  // Mock modu bayrağı (sadece debug + bağlantı hatasında devreye girer)
  final bool enableMockFallback;

  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.storageService,
    this.enableMockFallback = true,
  });

  /// Mock fallback'in çalışmasına izin verilip verilmediğini döner.
  ///
  /// NEDEN: Release APK'da sahte oturum açılmaması için mock sadece debug
  /// modda ve sunucuya ulaşılamadığında çalışır.
  bool get _mockAllowed => enableMockFallback && kDebugMode;

  @override
  Future<UserSession> register(RegisterRequestDto request) async {
    try {
      final response = await remoteDatasource.register(request);
      // NEDEN: E-posta doğrulama backend'de yok, kayıt sonrası oturum
      // doğrudan kalıcı yazılır ve kullanıcı ana ekrana alınır.
      return await _persistSession(response, userName: request.name);
    } on DioException catch (dioError) {
      // NEDEN: Sadece sunucu kapalı veya ulaşılamaz durumdaysa mock fallback devreye girer.
      // Sunucudan dönen doğrulama hataları (400, 409 vs.) kullanıcıya iletilmelidir.
      if (_mockAllowed && _isConnectionError(dioError)) {
        return _simulateMockRegister(request);
      }
      rethrow;
    }
  }

  @override
  Future<UserSession> login(LoginRequestDto request) async {
    try {
      final response = await remoteDatasource.login(request);
      return await _persistSession(response);
    } on DioException catch (dioError) {
      // NEDEN: Sadece sunucu kapalı veya ulaşılamaz durumdaysa mock fallback devreye girer.
      if (_mockAllowed && _isConnectionError(dioError)) {
        return _simulateMockLogin(request);
      }
      rethrow;
    }
  }

  @override
  Future<UserSession> verifyEmail(
    VerifyEmailRequestDto request, {
    String? userName,
  }) async {
    try {
      final response = await remoteDatasource.verifyEmail(request);
      return await _persistSession(response, userName: userName);
    } on DioException catch (dioError) {
      // NEDEN: Sadece sunucu kapalı veya ulaşılamaz durumdaysa mock fallback devreye girer.
      if (_mockAllowed && _isConnectionError(dioError)) {
        return _simulateMockVerifyEmail(request, userName: userName);
      }
      rethrow;
    }
  }

  @override
  Future<void> resendVerificationCode(ResendCodeRequestDto request) async {
    try {
      await remoteDatasource.resendVerificationCode(request);
    } on DioException catch (dioError) {
      // NEDEN: Sadece sunucu kapalıysa mock fallback simülasyonu çalışır.
      if (_mockAllowed && _isConnectionError(dioError)) {
        await Future.delayed(const Duration(milliseconds: 500));
        return;
      }
      rethrow;
    }
  }

  @override
  Future<UserSession?> getActiveSession() async {
    final token = await storageService.getToken();
    final userId = await storageService.getUserId();
    final sign = await storageService.getUserSign();

    if (token != null && userId != null && sign != null) {
      return UserSession(
        userId: userId,
        token: token,
        sign: sign,
      );
    }
    return null;
  }

  @override
  Future<void> logout() async {
    await storageService.clearAuth();
  }

  /// Token ve kullanıcı bilgilerini cihazın güvenli hafızasına yazar.
  Future<UserSession> _persistSession(
    AuthResponseDto dto, {
    String? userName,
  }) async {
    await storageService.saveToken(dto.token);
    await storageService.saveUserMeta(userId: dto.userId, sign: dto.sign);

    return UserSession(
      userId: dto.userId,
      token: dto.token,
      sign: dto.sign,
      name: userName,
    );
  }

  /// Bağlantı hatası kontrolü (Sunucu henüz kapalı mı?).
  bool _isConnectionError(DioException error) {
    return error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.unknown;
  }

  /// Backend hazır olana kadar offline test için simüle edilmiş kayıt.
  Future<UserSession> _simulateMockRegister(RegisterRequestDto request) async {
    // NEDEN: 600ms yapay gecikme gerçekçi UI yükleme hissi verir.
    await Future.delayed(const Duration(milliseconds: 600));
    // NEDEN: Doğrulama adımı yok, sahte oturum doğrudan kalıcı yazılır.
    final session = AuthMockData.mockRegister(request);
    await storageService.saveToken(session.token);
    await storageService.saveUserMeta(
      userId: session.userId,
      sign: session.sign,
    );
    return session;
  }

  /// Backend hazır olana kadar offline test için simüle edilmiş giriş.
  Future<UserSession> _simulateMockLogin(LoginRequestDto request) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final mockDto = AuthMockData.mockLoginDto(request);
    return _persistSession(mockDto);
  }

  /// Backend hazır olana kadar offline test için simüle edilmiş e-posta doğrulama.
  Future<UserSession> _simulateMockVerifyEmail(
    VerifyEmailRequestDto request, {
    String? userName,
  }) async {
    // NEDEN: 500ms yapay gecikme gerçekçi ağ hissi verir.
    await Future.delayed(const Duration(milliseconds: 500));
    final mockDto = AuthMockData.mockVerifyDto(request);
    return _persistSession(mockDto, userName: userName);
  }
}
