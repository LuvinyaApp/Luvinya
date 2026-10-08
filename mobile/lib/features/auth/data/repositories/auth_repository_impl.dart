// Dosya: lib/features/auth/data/repositories/auth_repository_impl.dart
// Amaç: Auth işlemlerini yürüten, hem canlı API hem de offline/mock modunu destekleyen repository.
// Backend bağı: POST /api/auth/register & POST /api/auth/login (docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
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
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;
  final SecureStorageService storageService;

  // Mock modu bayrağı (Backend henüz placeholder olduğu için varsayılan true)
  final bool enableMockFallback;

  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.storageService,
    this.enableMockFallback = true,
  });

  @override
  Future<UserSession> register(RegisterRequestDto request) async {
    try {
      final response = await remoteDatasource.register(request);
      // NEDEN: E-posta doğrulaması tamamlanmadan token cihaza kalıcı kaydedilmez.
      // Token kaydı yalnızca verifyEmail aşamasında gerçekleşir.
      return UserSession(
        userId: response.userId,
        token: response.token,
        sign: response.sign,
        name: request.name,
      );
    } on DioException catch (dioError) {
      // NEDEN: Sadece sunucu kapalı veya ulaşılamaz durumdaysa mock fallback devreye girer.
      // Sunucudan dönen doğrulama hataları (400, 409 vs.) kullanıcıya iletilmelidir.
      if (enableMockFallback && _isConnectionError(dioError)) {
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
      if (enableMockFallback && _isConnectionError(dioError)) {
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
      if (enableMockFallback && _isConnectionError(dioError)) {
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
      if (enableMockFallback && _isConnectionError(dioError)) {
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
    // 600ms yapay gecikme (gerçekçi UI yükleme hissi için)
    await Future.delayed(const Duration(milliseconds: 600));

    final calculatedSign = _calculateSignFromBirthDate(request.birthDate);
    // NEDEN: Mock modunda kayıt sonrası kalıcı depolama yapılmaz, e-posta doğrulanana kadar geçici tutulur.
    return UserSession(
      userId: 'mock-user-uuid-1234',
      token: 'mock.jwt.temp.token',
      sign: calculatedSign,
      name: request.name,
    );
  }

  /// Backend hazır olana kadar offline test için simüle edilmiş giriş.
  Future<UserSession> _simulateMockLogin(LoginRequestDto request) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final mockDto = const AuthResponseDto(
      userId: 'mock-user-uuid-1234',
      token: 'mock.jwt.token.eyJhbGciOiJIUzI1NiIsIn...',
      sign: 'taurus',
    );

    return _persistSession(mockDto);
  }

  /// Backend hazır olana kadar offline test için simüle edilmiş e-posta doğrulama.
  Future<UserSession> _simulateMockVerifyEmail(
    VerifyEmailRequestDto request, {
    String? userName,
  }) async {
    // 500ms yapay gecikme (gerçekçi ağ hissi için)
    await Future.delayed(const Duration(milliseconds: 500));

    // NEDEN: Mock modunda 6 haneli kod kontrol edilir (örn: 123456 veya herhangi 6 hane).
    if (request.code.trim().length != 6) {
      throw Exception('Lütfen 6 haneli doğrulama kodunu eksiksiz girin.');
    }

    final mockDto = const AuthResponseDto(
      userId: 'mock-verified-user-1234',
      token: 'mock.jwt.verified.token.eyJhbGciOiJIUzI1NiIsIn...',
      sign: 'taurus',
    );

    return _persistSession(mockDto, userName: userName);
  }

  /// Doğum tarihinden (YYYY-MM-DD) basit batı astrolojisi güneş burcunu hesaplar.
  String _calculateSignFromBirthDate(String birthDate) {
    try {
      final parts = birthDate.split('-');
      if (parts.length < 3) return 'taurus';
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);

      if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) return 'aries';
      if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) return 'taurus';
      if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) return 'gemini';
      if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) return 'cancer';
      if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) return 'leo';
      if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) return 'virgo';
      if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) return 'libra';
      if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) return 'scorpio';
      if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) return 'sagittarius';
      if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) return 'capricorn';
      if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) return 'aquarius';
      return 'pisces';
    } catch (_) {
      return 'taurus';
    }
  }
}
