// Dosya: lib/features/auth/presentation/screens/register_screen.dart
// Amaç: Minimalist profil ve astrolojik doğum bilgileri kayıt ekranı.
// Backend bağı: POST /api/auth/register (docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../controllers/auth_controller.dart';
import '../widgets/minimal_button.dart';
import '../widgets/minimal_text_field.dart';
import 'login_screen.dart';

/// Kullanıcı kayıt ve göksel profil oluşturma ekranı.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _birthPlaceController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _birthTimeController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _unknownBirthTime = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _birthPlaceController.dispose();
    _birthDateController.dispose();
    _birthTimeController.dispose();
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
        _birthDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  /// Doğum saati seçici penceresini açar.
  Future<void> _selectBirthTime() async {
    if (_unknownBirthTime) return;

    final initial = _selectedTime ?? const TimeOfDay(hour: 12, minute: 0);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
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
        _selectedTime = picked;
        final hour = picked.hour.toString().padLeft(2, '0');
        final minute = picked.minute.toString().padLeft(2, '0');
        _birthTimeController.text = '$hour:$minute';
      });
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen doğum tarihini seç.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // NEDEN: Doğum saati bilinmiyorsa astrolojide standart olarak öğle 12:00 kabul edilir.
    final finalBirthTime = _unknownBirthTime
        ? '12:00'
        : (_birthTimeController.text.isNotEmpty ? _birthTimeController.text : null);

    final success = await ref.read(authControllerProvider.notifier).register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          birthDate: _birthDateController.text,
          birthTime: finalBirthTime,
          birthPlace: _birthPlaceController.text.trim().isNotEmpty
              ? _birthPlaceController.text.trim()
              : null,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      final session = ref.read(authControllerProvider).value;
      final signName = session?.sign.toUpperCase() ?? 'BOĞA';

      _showWelcomeDialog(signName);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kayıt oluşturulamadı, lütfen bilgileri kontrol et.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  /// Kayıt başarılı olduğunda kullanıcıyı burcuyla karşılayan zarif dialog.
  void _showWelcomeDialog(String sign) {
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
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.sageSubtle,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: AppColors.sagePrimary,
                  size: 26,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Aramıza Hoş Geldin',
                style: AppTypography.displayMedium.copyWith(fontSize: 24),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Göksel enerjin hesaplandı.\nGüneş Burcun: $sign ✦',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.sagePrimary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              MinimalButton(
                text: 'Yolculuğa Başla',
                onPressed: () {
                  Navigator.of(dialogCtx).pop();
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
                  'Profilini Oluştur',
                  style: AppTypography.displayMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Gökyüzü ritmini seninle eşleştirelim.',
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
                        color: AppColors.textEspresso.withOpacity(0.02),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MinimalTextField(
                        label: 'Adın / Nasıl seslenelim?',
                        hint: 'Örn: Merve',
                        controller: _nameController,
                        validator: (val) {
                          if (val == null || val.trim().length < 2) {
                            return 'Lütfen en az 2 karakterli adını gir.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      MinimalTextField(
                        label: 'E-posta Adresi',
                        hint: 'ornek@email.com',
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
                        label: 'Şifre',
                        hint: '••••••••',
                        controller: _passwordController,
                        isPassword: true,
                        validator: (val) {
                          if (val == null || val.length < 6) {
                            return 'Şifre en az 6 karakter olmalıdır.';
                          }
                          return null;
                        },
                      ),

                      // Göksel Bilgiler Bölümü
                      const SizedBox(height: 20),
                      const Divider(color: AppColors.borderSoft, height: 1),
                      const SizedBox(height: 16),
                      Text(
                        'DOĞUM BİLGİLERİ (GÖKSEL KONUM)',
                        style: AppTypography.labelUppercase.copyWith(
                          color: AppColors.sagePrimary,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Doğum Tarihi (Takvim Seçici)
                      MinimalTextField(
                        label: 'Doğum Tarihi *',
                        hint: 'YYYY-MM-DD (Seçmek için dokun)',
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
                      const SizedBox(height: 14),

                      // Doğum Saati ve Bilmiyorum Toggle
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            flex: 5,
                            child: MinimalTextField(
                              label: 'Doğum Saati',
                              hint: '14:30',
                              controller: _birthTimeController,
                              readOnly: true,
                              enabled: !_unknownBirthTime,
                              onTap: _selectBirthTime,
                              suffixIcon: const Icon(
                                Icons.access_time,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 4,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Checkbox(
                                      value: _unknownBirthTime,
                                      activeColor: AppColors.sagePrimary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      onChanged: (val) {
                                        setState(() {
                                          _unknownBirthTime = val ?? false;
                                          if (_unknownBirthTime) {
                                            _birthTimeController.text = '12:00';
                                          } else {
                                            _birthTimeController.clear();
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Saatimi bilmiyorum',
                                      style: AppTypography.bodySmall.copyWith(
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Doğum Yeri (Şehir)
                      MinimalTextField(
                        label: 'Doğum Yeri (Şehir / İlçe)',
                        hint: 'Örn: İstanbul',
                        controller: _birthPlaceController,
                      ),
                      const SizedBox(height: 24),

                      // Kayıt Butonu
                      MinimalButton(
                        text: 'Yolculuğa Başla',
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
                        'Zaten bir hesabın var mı? ',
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
                          'Giriş Yap',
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
