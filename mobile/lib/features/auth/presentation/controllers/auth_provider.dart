// Dosya: lib/features/auth/presentation/controllers/auth_provider.dart
// Amaç: Giriş, kayıt ve oturum durumunu yöneten Riverpod controller.
// Backend bağı: AuthRepository üzerinden /Auth/Register, /Auth/Login, /Auth/VerifyEmail
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/forgot_password_request_dto.dart';
import '../../data/models/login_request_dto.dart';
import '../../data/models/register_request_dto.dart';
import '../../data/models/resend_code_request_dto.dart';
import '../../data/models/reset_password_request_dto.dart';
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
  ///
  /// NEDEN: Backend girişte kullanıcı adı (username) bekler; e-posta değil.
  Future<bool> login({required String username, required String password}) async {
    state = const AsyncValue.loading();
    try {
      final request = LoginRequestDto(username: username, password: password);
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
  /// NEDEN: Kayıt yanıtında token DÖNMEZ (backend sadece onay mesajı döner);
  /// kullanıcı e-postasına gelen OTP kodunu VerifyEmail ile onaylayınca
  /// oturum açılır. Bu yüzden burada state'e oturum yazılmaz, sadece
  /// başarı/başarısızlık döner; ekran EmailVerificationScreen'e yönlendirir.
  /// NEDEN: [username] gerçek isim değil, backend'deki unique kullanıcı adıdır;
  /// benzersizlik sunucuda denetlenir (400 + "daha önce alınmış").
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String birthDate,
    required String gender,
  }) async {
    state = const AsyncValue.loading();
    try {
      final request = RegisterRequestDto(
        username: username,
        email: email,
        password: password,
        birthDate: birthDate,
        gender: gender,
      );
      await _repository.register(request);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// E-posta doğrulama kodunu (OTP) onaylar ve aktif oturumu başlatır.
  ///
  /// [username] kayıt ekranında girilen unique kullanıcı adıdır; oturum
  /// karşılamasında aynısı gösterilir (backend ayrıca isim döndürmez).
  Future<bool> verifyEmail({
    required String email,
    required String code,
    String? username,
  }) async {
    state = const AsyncValue.loading();
    try {
      final request = VerifyEmailRequestDto(email: email, code: code);
      final session = await _repository.verifyEmail(request, username: username);
      state = AsyncValue.data(session);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Doğrulama kodunu tekrar e-postaya gönderir.
  ///
  /// NEDEN: state'e dokunmaz; OTP ekranındaki geri sayım/tekrar gönderim
  /// durumu ayrı controller (EmailVerificationController) tarafından yönetilir.
  Future<bool> resendVerificationCode(String email) async {
    try {
      final request = ResendCodeRequestDto(email: email);
      await _repository.resendVerificationCode(request);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Şifre sıfırlama kodunu e-postaya gönderir.
  ///
  /// NEDEN: state'e oturum yazılmaz; ekran ResetPasswordScreen'e yönlendirir.
  /// Backend yanıtındaki debug kodu UI'da gösterilmez.
  Future<bool> forgotPassword({required String email}) async {
    try {
      final request = ForgotPasswordRequestDto(email: email);
      await _repository.forgotPassword(request);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Doğrulama kodu ile yeni şifreyi kaydeder.
  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      final request = ResetPasswordRequestDto(
        email: email,
        code: code,
        newPassword: newPassword,
      );
      await _repository.resetPassword(request);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Son başarısız işlemden gelen temiz hata mesajını döner.
  String? get lastErrorMessage {
    final error = state.error;
    if (error == null) return null;
    // NEDEN: Repository Exception temiz mesajla fırlatır; 'Exception: ' öneki
    // kullanıcıdan gizlenir.
    return error.toString().replaceFirst('Exception: ', '');
  }

  /// Oturumu kapatır.
  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncValue.data(null);
  }
}
