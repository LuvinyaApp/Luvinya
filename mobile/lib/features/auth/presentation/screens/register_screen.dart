// Dosya: lib/features/auth/presentation/screens/register_screen.dart
// Amaç: Minimalist profil ve astrolojik doğum bilgileri kayıt ekranı.
// Backend bağı: POST /api/auth/register (docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../data/models/register_request_dto.dart';
import '../controllers/auth_provider.dart';
import '../widgets/minimal_button.dart';
import '../widgets/minimal_text_field.dart';
import 'email_verification_screen.dart';
import 'login_screen.dart';

/// Kullanıcı kayıt ve göksel profil oluşturma ekranı.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _birthDateController = TextEditingController();

  DateTime? _selectedDate;
  String _selectedGender = 'female'; // 'female', 'male', 'other'
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  /// Doğum tarihi seçici takvimini açar.
  Future<void> _selectBirthDate() async {
    final now = DateTime.now();
    final initial = _selectedDate ?? DateTime(2000, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1930),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.sagePrimary,
              onPrimary: AppColors.surfaceWhite,
              onSurface: AppColors.textEspresso,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        // NEDEN: Sözleşme tarihi YYYY-MM-DD ister, tek formatlayıcıdan geçer.
        _birthDateController.text = DateFormatter.toApiDay(picked);
      });
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.birthDateRequired),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final success = await ref.read(authControllerProvider.notifier).register(
          username: _usernameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          birthDate: _birthDateController.text,
          gender: _selectedGender,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      // NEDEN: Kayıt yanıtı yalnızca onay mesajı içerir (token yok); kullanıcı
      // e-postasına gönderilen 6 haneli OTP kodunu girmesi için doğrulama
      // ekranına yönlendirilir. Oturum VerifyEmail sonrası açılır.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.registerSuccessInfo),
          backgroundColor: AppColors.sagePrimary,
        ),
      );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EmailVerificationScreen(
            email: _emailController.text.trim(),
            username: _usernameController.text.trim(),
          ),
        ),
      );
    } else {
      final errorMessage = ref.read(authControllerProvider.notifier).lastErrorMessage ??
          AppStrings.registerErrorFallback;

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
                  AppStrings.registerTitle,
                  style: AppTypography.displayMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.registerSubtitle,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: 24),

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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MinimalTextField(
                        label: AppStrings.usernameLabel,
                        hint: AppStrings.registerUsernameHint,
                        controller: _usernameController,
                        validator: (val) {
                          // NEDEN: Benzersizlik sunucuda denetlenir; burada sadece
                          // yazım kuralı elenir. Çakışma mesajı backend 400'ünden gelir.
                          final code =
                              RegisterRequestDto.validateUsername(val);
                          if (code == 'empty') {
                            return AppStrings.usernameEmpty;
                          }
                          if (code == 'tooShort') {
                            return AppStrings.usernameTooShort;
                          }
                          if (code == 'invalidChars') {
                            return AppStrings.usernameInvalidChars;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      MinimalTextField(
                        label: AppStrings.emailLabel,
                        hint: AppStrings.emailHint,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (val) {
                          if (val == null || !val.contains('@')) {
                            return 'Geçerli bir e-posta adresi gir.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      MinimalTextField(
                        label: AppStrings.passwordLabel,
                        hint: AppStrings.passwordHint,
                        controller: _passwordController,
                        isPassword: true,
                        validator: (val) {
                          if (val == null || val.length < 6) {
                            return 'Şifre en az 6 karakter olmalıdır.';
                          }
                          return null;
                        },
                      ),

                      // Göksel Profil & Cinsiyet Bölümü
                      const SizedBox(height: 20),
                      const Divider(color: AppColors.borderSoft, height: 1),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.celestialProfile,
                        style: AppTypography.labelUppercase.copyWith(
                          color: AppColors.sagePrimary,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Doğum Tarihi (Takvim Seçici)
                      MinimalTextField(
                        label: AppStrings.birthDateLabel,
                        hint: AppStrings.birthDateHint,
                        controller: _birthDateController,
                        readOnly: true,
                        onTap: _selectBirthDate,
                        suffixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: AppColors.sagePrimary,
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Doğum tarihi burç hesabı için zorunludur.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Cinsiyet Seçimi
                      Text(
                        AppStrings.genderLabel,
                        style: AppTypography.labelUppercase.copyWith(
                          color: AppColors.sagePrimary,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildGenderSelector(),
                      const SizedBox(height: 24),

                      // Kayıt Butonu
                      MinimalButton(
                        text: AppStrings.startJourney,
                        isLoading: _isLoading,
                        onPressed: _handleRegister,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Zaten Hesabım Var
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.haveAccount,
                        style: AppTypography.bodySmall,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                        child: Text(
                          AppStrings.loginLink,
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

  /// Kadın, Erkek ve Diğer seçeneklerini içeren zarif ve minimalist cinsiyet seçici.
  Widget _buildGenderSelector() {
    final options = [
      {'key': 'female', 'label': 'Kadın', 'icon': Icons.female},
      {'key': 'male', 'label': 'Erkek', 'icon': Icons.male},
      {'key': 'other', 'label': 'Diğer', 'icon': Icons.auto_awesome_outlined},
    ];

    return Row(
      children: options.map((opt) {
        final key = opt['key'] as String;
        final label = opt['label'] as String;
        final icon = opt['icon'] as IconData;
        final isSelected = _selectedGender == key;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: key == 'female' ? 0 : 4,
              right: key == 'other' ? 0 : 4,
            ),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedGender = key;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.sageSubtle : AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.sagePrimary : AppColors.borderSoft,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: isSelected ? AppColors.sagePrimary : AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: AppTypography.bodySmall.copyWith(
                        color: isSelected ? AppColors.sagePrimary : AppColors.textMuted,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
