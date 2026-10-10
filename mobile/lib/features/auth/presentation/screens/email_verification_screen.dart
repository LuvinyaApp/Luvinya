// Dosya: lib/features/auth/presentation/screens/email_verification_screen.dart
// Amaç: Kayıt sonrası e-postaya gönderilen 6 haneli OTP kodunu doğrulama ekranı.
// Backend bağı: POST /api/auth/verify-email & POST /api/auth/resend-code (docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../controllers/email_verification_provider.dart';
import '../widgets/minimal_button.dart';
import '../widgets/otp_code_input.dart';

/// E-posta doğrulama OTP kodu giriş ve onay ekranı.
///
/// NEDEN: Backend verify-email yanıtında burç (sign) DÖNDÜRMEZ; ekran yalnızca
/// email + (opsiyonel) kullanıcı adı ile ilerler.
// TODO(BACKEND): Backend sign ürettiğinde burç bilgisi karşılama ekranına taşınacak.
class EmailVerificationScreen extends ConsumerStatefulWidget {
  final String email;
  // NEDEN: Kayıt ekranındaki unique kullanıcı adı taşınır; karşılama ve
  // oturumda gerçek isim yerine aynısı gösterilir.
  final String? username;

  const EmailVerificationScreen({
    super.key,
    required this.email,
    this.username,
  });

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  final GlobalKey<OtpCodeInputState> _otpKey = GlobalKey<OtpCodeInputState>();
  String _enteredCode = '';

  /// Gizlilik için e-posta adresini 'm***e@domain.com' şeklinde maskeler.
  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;

    final name = parts[0];
    final domain = parts[1];

    if (name.length <= 2) {
      return '$name***@$domain';
    }

    // NEDEN: İlk ve son harf korunur, ortası maskelenir (gizlilik + tanınabilirlik).
    final first = name.substring(0, 1);
    // NEDEN: Son karakter için length-1 kullanılır, boş string riski yoktur (uzunluk >2 kontrol edildi).
    final last = name.substring(name.length - 1);
    return '$first***$last@$domain';
  }

  /// Doğrulama işlemini tetikler.
  Future<void> _handleVerify() async {
    if (_enteredCode.length != 6) return;

    final controller = ref.read(emailVerificationControllerProvider.notifier);
    final success = await controller.verifyCode(
      email: widget.email,
      code: _enteredCode,
      username: widget.username,
    );

    if (!mounted) return;

    if (success) {
      _showWelcomeDialog();
    }
  }

  /// Doğrulama başarılı olduğunda göksel karşılama dialogu gösterir.
  void _showWelcomeDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceWhite,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.all(28),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.sageSubtle,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: AppColors.sagePrimary,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppStrings.verifiedTitle,
                style: AppTypography.displayMedium.copyWith(fontSize: 22),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                // NEDEN: Backend burç döndürmediği için metin burçsuz;
                // TODO(BACKEND) notu sınıf üstünde işaretli.
                AppStrings.verifiedBody,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.sagePrimary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              MinimalButton(
                text: AppStrings.startJourney,
                onPressed: () {
                  Navigator.of(dialogCtx).pop();
                  // NEDEN: Tüm auth rotaları temizlenerek AuthGate'in yeni aktif
                  // oturumu algılaması ve Dashboard'a geçiş yapması sağlanır.
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(emailVerificationControllerProvider);
    final maskedEmail = _maskEmail(widget.email);

    return Scaffold(
      backgroundColor: AppColors.linenBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppColors.textEspresso),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),

              // Zarf / Yıldız Rozeti
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.sageSubtle.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.sagePrimary.withValues(alpha: 0.2)),
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  color: AppColors.sagePrimary,
                  size: 30,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                AppStrings.verifyTitle,
                style: AppTypography.displayMedium.copyWith(fontSize: 26),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textMuted,
                      height: 1.5,
                    ),
                    children: [
                      const TextSpan(text: AppStrings.verifyLead),
                      TextSpan(
                        text: maskedEmail,
                        style: const TextStyle(
                          color: AppColors.textEspresso,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: AppStrings.verifyTail),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // E-postayı yanlış yazan kullanıcı için geri dön seçeneği
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  AppStrings.changeEmail,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.sagePrimary,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),

              const SizedBox(height: 36),

              // 6 Haneli OTP Giriş Alanı
              OtpCodeInput(
                key: _otpKey,
                length: 6,
                hasError: state.errorMessage != null,
                enabled: !state.isLoading,
                onChanged: (code) {
                  setState(() => _enteredCode = code);
                  if (state.errorMessage != null) {
                    ref.read(emailVerificationControllerProvider.notifier).clearError();
                  }
                },
                onCompleted: (code) {
                  setState(() => _enteredCode = code);
                  _handleVerify();
                },
              ),

              const SizedBox(height: 16),

              // Hata veya Bilgi Mesajı
              if (state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 16, color: AppColors.errorRed),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          state.errorMessage!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.errorRed,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                )
              else if (state.infoMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle_outline, size: 16, color: AppColors.sagePrimary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          state.infoMessage!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.sagePrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Doğrula Butonu
              MinimalButton(
                text: AppStrings.verifyButton,
                isLoading: state.isLoading,
                onPressed: _enteredCode.length == 6 && !state.isLoading
                    ? _handleVerify
                    : null,
              ),

              const SizedBox(height: 28),

              // Geri Sayım ve Tekrar Gönderim
              if (state.remainingSeconds > 0)
                Text(
                  'Kodu tekrar istemek için ${state.remainingSeconds.toString().padLeft(2, '0')} saniye bekle',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                )
              else
                TextButton(
                  onPressed: state.canResend
                      ? () {
                          ref
                              .read(emailVerificationControllerProvider.notifier)
                              .resendCode(widget.email);
                        }
                      : null,
                  child: Text(
                    state.isResending ? AppStrings.codeSending : AppStrings.codeResend,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.sagePrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
