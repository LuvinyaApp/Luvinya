// Dosya: lib/features/auth/presentation/screens/forgot_password_screen.dart
// Amaç: Şifre sıfırlama kodu talebi ekranı (e-posta gir -> kod gönder).
// Backend bağı: POST /Auth/ForgotPassword (bkz docs/api-contract.md v3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../controllers/auth_provider.dart';
import '../widgets/minimal_button.dart';
import '../widgets/minimal_text_field.dart';
import 'reset_password_screen.dart';

/// Şifre sıfırlama kodu talebi ekranı.
///
/// NEDEN: Backend yanıtındaki `verificationCodeDebug` alanı burada
/// gösterilmez; kullanıcı kodu yalnızca e-postasından alır ve
/// ResetPasswordScreen'e geçer.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final success =
        await ref.read(authControllerProvider.notifier).forgotPassword(
              email: email,
            );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.forgotPasswordSuccess),
          backgroundColor: AppColors.sagePrimary,
        ),
      );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(email: email),
        ),
      );
    } else {
      final errorMessage = ref
              .read(authControllerProvider.notifier)
              .lastErrorMessage ??
          AppStrings.forgotPasswordErrorFallback;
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
                  AppStrings.forgotPasswordTitle,
                  style: AppTypography.displayMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.forgotPasswordSubtitle,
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
                        label: AppStrings.emailLabel,
                        hint: AppStrings.emailHint,
                        controller: _emailController,
                        validator: (value) {
                          final clean = value?.trim() ?? '';
                          if (clean.isEmpty) {
                            return 'Lütfen e-posta adresini gir.';
                          }
                          if (!clean.contains('@') || !clean.contains('.')) {
                            return 'Geçerli bir e-posta gir.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      MinimalButton(
                        text: AppStrings.forgotPasswordButton,
                        isLoading: _isLoading,
                        onPressed: _handleSendCode,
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
