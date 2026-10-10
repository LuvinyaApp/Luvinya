// Dosya: lib/features/auth/presentation/controllers/email_verification_provider.dart
// Amaç: E-posta doğrulama OTP ekranı durumunu (Geri sayım sayacı, kod kontrolü, tekrar gönderim) yönetir.
// Backend bağı: POST /api/auth/verify-email & POST /api/auth/resend-code
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import 'auth_provider.dart';

/// E-posta doğrulama ekranı durum modeli.
class EmailVerificationState {
  final bool isLoading;
  final bool isResending;
  final int remainingSeconds;
  final String? errorMessage;
  final String? infoMessage;
  final bool isSuccess;

  const EmailVerificationState({
    this.isLoading = false,
    this.isResending = false,
    this.remainingSeconds = 60,
    this.errorMessage,
    this.infoMessage,
    this.isSuccess = false,
  });

  /// Kullanıcının yeni bir kod talep edip edemeyeceğini belirtir.
  bool get canResend => remainingSeconds <= 0 && !isResending && !isLoading;

  EmailVerificationState copyWith({
    bool? isLoading,
    bool? isResending,
    int? remainingSeconds,
    String? errorMessage,
    String? infoMessage,
    bool? isSuccess,
  }) {
    return EmailVerificationState(
      isLoading: isLoading ?? this.isLoading,
      isResending: isResending ?? this.isResending,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      errorMessage: errorMessage,
      infoMessage: infoMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

/// E-posta doğrulama kontrolörü Provider'ı.
final emailVerificationControllerProvider = StateNotifierProvider.autoDispose<
    EmailVerificationController, EmailVerificationState>((ref) {
  final authNotifier = ref.watch(authControllerProvider.notifier);
  return EmailVerificationController(authNotifier);
});

/// OTP doğrulama ekranı durum ve geri sayım yöneticisi.
class EmailVerificationController extends StateNotifier<EmailVerificationState> {
  final AuthController _authController;
  Timer? _timer;

  EmailVerificationController(this._authController)
      : super(const EmailVerificationState()) {
    startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// 60 saniyelik geri sayım sayacını başlatır.
  void startCountdown([int seconds = 60]) {
    _timer?.cancel();
    state = state.copyWith(remainingSeconds: seconds, errorMessage: null);

    // NEDEN: Kullanıcının art arda istek atarak sunucuyu boğmasını engellemek için
    // 1 saniye aralıklarla 60 saniyelik cooldown sayacı çalıştırılır.
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 1) {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      } else {
        timer.cancel();
        state = state.copyWith(remainingSeconds: 0);
      }
    });
  }

  /// 6 haneli doğrulama kodunu backend'e iletir.
  ///
  /// [username] kayıt ekranındaki unique kullanıcı adıdır; oturumda aynısı
  /// taşınır (backend ayrıca isim döndürmez).
  Future<bool> verifyCode({
    required String email,
    required String code,
    String? username,
  }) async {
    final cleanCode = code.trim();
    // NEDEN: Backend 6 hane bekler, eksik kodla ağ isteği atılmaz.
    if (cleanCode.length != 6) {
      state = state.copyWith(
        errorMessage: AppStrings.codeIncomplete,
      );
      return false;
    }

    state = state.copyWith(isLoading: true, errorMessage: null, infoMessage: null);

    final success = await _authController.verifyEmail(
      email: email,
      code: cleanCode,
      username: username,
    );

    if (success) {
      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } else {
      // NEDEN: Backend'in döndürdüğü spesifik mesaj (örn: "Girilen doğrulama
      // kodu hatalı!") varsa onu gösterilir; yoksa genel uyarı metnine düşülür.
      final backendMessage = _authController.lastErrorMessage;
      state = state.copyWith(
        isLoading: false,
        errorMessage: backendMessage ?? AppStrings.codeInvalid,
      );
      return false;
    }
  }

  /// Doğrulama kodunu tekrar talep eder.
  Future<void> resendCode(String email) async {
    if (!state.canResend) return;

    state = state.copyWith(isResending: true, errorMessage: null, infoMessage: null);

    final success = await _authController.resendVerificationCode(email);

    if (success) {
      state = state.copyWith(
        isResending: false,
        infoMessage: AppStrings.codeResent,
      );
      startCountdown(60);
    } else {
      state = state.copyWith(
        isResending: false,
        errorMessage: AppStrings.codeResendFail,
      );
    }
  }

  /// Hata mesajını temizler.
  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(errorMessage: null);
    }
  }
}
