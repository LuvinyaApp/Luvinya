// Dosya: lib/features/auth/presentation/screens/reset_password_screen.dart
// Amaç: Sıfırlama kodu + yeni şifre ile şifre güncelleme ekranı.
// Backend bağı: POST /Auth/ResetPassword (bkz docs/api-contract.md v3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../controllers/auth_provider.dart';
import '../widgets/minimal_button.dart';
import '../widgets/minimal_text_field.dart';

/// Yeni şifre belirleme ekranı.
///
/// NEDEN: Kod 6 hanelidir (backend `Random.Shared.Next(100000, 999999)`
/// üretir, Redis'te 10 dakika yaşar). Eksik kodla ağ isteği atılmaz.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success =
        await ref.read(authControllerProvider.notifier).resetPassword(
              email: widget.email,
              code: _codeController.text.trim(),
              newPassword: _passwordController.text,
            );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.resetPasswordSuccess),
          backgroundColor: AppColors.sagePrimary,
        ),
      );
      // NEDEN: Şifre güncellenince refresh token sıfırlanır; kullanıcı yeni
      // şifresiyle giriş ekranına döner.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      final errorMessage = ref
              .read(authControllerProvider.notifier)
              .lastErrorMessage ??
          AppStrings.resetPasswordErrorFallback;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.linenBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.resetPasswordTitle,
                  style: AppTypography.displayMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.resetPasswordSubtitle,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Column(
                    children: [
                      MinimalTextField(
                        label: AppStrings.resetCodeLabel,
                        hint: AppStrings.resetCodeHint,
                        controller: _codeController,
                        validator: (value) {
                          if ((value?.trim().length ?? 0) != 6) {
                            return 'Lütfen 6 haneli kodu gir.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      MinimalTextField(
                        label: AppStrings.newPasswordLabel,
                        hint: AppStrings.newPasswordHint,
                        controller: _passwordController,
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.length < 6) {
                            return 'Şifre en az 6 karakter olmalıdır.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      MinimalButton(
                        text: AppStrings.resetPasswordButton,
                        isLoading: _isLoading,
                        onPressed: _handleReset,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
