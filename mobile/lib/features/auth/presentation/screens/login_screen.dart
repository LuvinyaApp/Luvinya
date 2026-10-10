// Dosya: lib/features/auth/presentation/screens/login_screen.dart
// Amaç: Minimalist ve sade kullanıcı giriş ekranı.
// Backend bağı: POST /api/auth/login (docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../controllers/auth_provider.dart';
import '../widgets/minimal_button.dart';
import '../widgets/minimal_text_field.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

/// Kullanıcı giriş ekranı.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await ref.read(authControllerProvider.notifier).login(
          username: _usernameController.text.trim(),
          password: _passwordController.text,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.loginSuccess),
          backgroundColor: AppColors.sagePrimary,
        ),
      );
      // Giriş yapıldığında root'a veya ana sayfaya dön
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      // NEDEN: Backend'in döndürdüğü spesifik mesaj varsa onu göster;
      // yoksa kullanıcıya dönük yedek metne düş.
      final errorMessage = ref.read(authControllerProvider.notifier).lastErrorMessage ??
          AppStrings.loginErrorFallback;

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
                // Başlıklar
                Text(
                  AppStrings.loginTitle,
                  style: AppTypography.displayMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.loginSubtitle,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 32),

                // Form Kartı
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderSoft),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textEspresso.withValues(alpha: 0.02),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // NEDEN: Backend girişi kullanıcı adıyla yapar (e-posta ile
                      // eşleşme yok), bu yüzden alan username bekler.
                      MinimalTextField(
                        label: AppStrings.usernameLabel,
                        hint: AppStrings.usernameHint,
                        controller: _usernameController,
                        validator: (value) {
                          // NEDEN: Login de aynı unique kullanıcı adıyla yapılır;
                          // metin merkezi depodan gelir (AGENTS.md Madde 11).
                          if (value == null || value.trim().isEmpty) {
                            return AppStrings.usernameEmpty;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      MinimalTextField(
                        label: AppStrings.passwordLabel,
                        hint: AppStrings.passwordHint,
                        controller: _passwordController,
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Lütfen şifreni gir.';
                          }
                          if (value.length < 6) {
                            return 'Şifre en az 6 karakter olmalıdır.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Şifremi Unuttum
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            // NEDEN: Backend'de ForgotPassword/ResetPassword
                            // uçları canlı; akışForgotPasswordScreen ile başlar.
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const ForgotPasswordScreen(),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            AppStrings.forgotPassword,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.sagePrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Giriş Butonu
                      MinimalButton(
                        text: AppStrings.loginButton,
                        isLoading: _isLoading,
                        onPressed: _handleLogin,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Alt Kayıt Bağlantısı
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.noAccountYet,
                        style: AppTypography.bodySmall,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                        child: Text(
                          AppStrings.registerNow,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.sagePrimary,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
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
