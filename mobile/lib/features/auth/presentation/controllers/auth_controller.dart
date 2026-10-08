// Dosya: lib/features/auth/presentation/controllers/auth_controller.dart
// Amaç: Giriş, kayıt ve oturum durumunu yöneten Riverpod controller.
// Backend bağı: AuthRepository üzerinden docs/api-contract.md uç noktaları
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/login_request_dto.dart';
import '../../data/models/register_request_dto.dart';
import '../../data/models/resend_code_request_dto.dart';
import '../../data/models/verify_email_request_dto.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_session.dart';
import '../../domain/repositories/auth_repository.dart';

/// Auth Repository Provider'ı.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioClientProvider);
  final storageService = ref.watch(secureStorageServiceProvider);
  final datasource = AuthRemoteDatasource(dio);

  return AuthRepositoryImpl(
    remoteDatasource: datasource,
    storageService: storageService,
    enableMockFallback: true, // Backend hazır olana kadar offline denemeyi sağlar
  );
});

/// Kullanıcı oturum durumunu yöneten Riverpod StateNotifier Provider.
final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<UserSession?>>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthController(repository);
});

/// Auth iş mantığını ve UI durumlarını (loading, data, error) yöneten kontrolör.
class AuthController extends StateNotifier<AsyncValue<UserSession?>> {
  final AuthRepository _repository;

  AuthController(this._repository) : super(const AsyncValue.loading()) {
    checkInitialSession();
  }

  /// Cihazda önceden açılmış oturum var mı kontrol eder.
  Future<void> checkInitialSession() async {
    try {
      final session = await _repository.getActiveSession();
      state = AsyncValue.data(session);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Kullanıcı girişi yapar.
  Future<bool> login({required String email, required String password}) async {
    state = const AsyncValue.loading();
    try {
      final request = LoginRequestDto(email: email, password: password);
      final session = await _repository.login(request);
      state = AsyncValue.data(session);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Yeni kullanıcı kaydı oluşturur.
  ///
  /// NEDEN: E-posta doğrulaması akışında, kayıt başarılı olduğunda doğrudan
  /// 'state = AsyncValue.data(session)' yapılmaz, çünkü AuthGate bunu dinler ve
  /// kullanıcıyı e-posta doğrulamadan Dashboard'a geçirir. Bunun yerine session döner,
  /// oturum doğrulanana kadar geçici tutulur ve UI EmailVerificationScreen'e yönlendirir.
  Future<UserSession?> register({
    required String name,
    required String email,
    required String password,
    required String birthDate,
    required String gender,
  }) async {
    state = const AsyncValue.loading();
    try {
      final request = RegisterRequestDto(
        name: name,
        email: email,
        password: password,
        birthDate: birthDate,
        gender: gender,
      );
      final session = await _repository.register(request);
      state = const AsyncValue.data(null);
      return session;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// E-posta doğrulama kodunu (OTP) onaylar ve aktif oturumu başlatır.
  Future<bool> verifyEmail({
    required String email,
    required String code,
    String? userName,
  }) async {
    state = const AsyncValue.loading();
    try {
      final request = VerifyEmailRequestDto(email: email, code: code);
      final session = await _repository.verifyEmail(request, userName: userName);
      state = AsyncValue.data(session);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Doğrulama kodunu tekrar e-postaya gönderir.
  Future<bool> resendVerificationCode(String email) async {
    try {
      final request = ResendCodeRequestDto(email: email);
      await _repository.resendVerificationCode(request);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Oturumu kapatır.
  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncValue.data(null);
  }
}
