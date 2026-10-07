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

/// Kimlik doğrulama repository uygulaması.
///
/// NEDEN: Backend henüz yerelde veya sunucuda aktif değilken uygulamanın test
/// edilebilmesi için 'Contract-Ready Mock Fallback' deseni uygulanmıştır.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _remoteDatasource;
  final SecureStorageService _storageService;

  // Mock modu bayrağı (Backend henüz placeholder olduğu için varsayılan true)
  final bool enableMockFallback;

  AuthRepositoryImpl({
    required AuthRemoteDatasource remoteDatasource,
    required SecureStorageService storageService,
    this.enableMockFallback = true,
  })  : _remoteDatasource = remoteDatasource,
        _storageService = storageService;

  @override
  Future<UserSession> register(RegisterRequestDto request) async {
    try {
      final response = await _remoteDatasource.register(request);
      return _persistSession(response, userName: request.name);
    } on DioException catch (dioError) {
      // NEDEN: Backend kapalı veya ulaşılamaz durumdaysa mock fallback devreye girer.
      if (enableMockFallback && _isConnectionError(dioError)) {
        return _simulateMockRegister(request);
      }
      rethrow;
    } catch (_) {
      if (enableMockFallback) {
        return _simulateMockRegister(request);
      }
      rethrow;
    }
  }

  @override
  Future<UserSession> login(LoginRequestDto request) async {
    try {
      final response = await _remoteDatasource.login(request);
      return _persistSession(response);
    } on DioException catch (dioError) {
      if (enableMockFallback && _isConnectionError(dioError)) {
        return _simulateMockLogin(request);
      }
      rethrow;
    } catch (_) {
      if (enableMockFallback) {
        return _simulateMockLogin(request);
      }
      rethrow;
    }
  }

  @override
  Future<UserSession?> getActiveSession() async {
    final token = await _storageService.getToken();
    final userId = await _storageService.getUserId();
    final sign = await _storageService.getUserSign();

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
    await _storageService.clearAuth();
  }

  /// Token ve kullanıcı bilgilerini cihazın güvenli hafızasına yazar.
  Future<UserSession> _persistSession(
    AuthResponseDto dto, {
    String? userName,
  }) async {
    await _storageService.saveToken(dto.token);
    await _storageService.saveUserMeta(userId: dto.userId, sign: dto.sign);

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
    final mockDto = AuthResponseDto(
      userId: 'mock-user-uuid-1234',
      token: 'mock.jwt.token.eyJhbGciOiJIUzI1NiIsIn...',
      sign: calculatedSign,
    );

    return _persistSession(mockDto, userName: request.name);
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
