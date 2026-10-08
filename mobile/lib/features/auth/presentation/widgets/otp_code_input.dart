// Dosya: lib/features/auth/presentation/widgets/otp_code_input.dart
// Amaç: 6 haneli e-posta doğrulama kodu (OTP) taktil giriş bileşeni.
// Backend bağı: POST /api/auth/verify-email (docs/api-contract.md)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// 6 haneli OTP doğrulama kodu giriş alanı.
///
/// Otomatik odak ilerletme, geri silme (backspace) ve panodan yapıştırma (paste)
/// desteğine sahiptir.
class OtpCodeInput extends StatefulWidget {
  final int length;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final bool hasError;
  final bool enabled;

  const OtpCodeInput({
    super.key,
    this.length = 6,
    required this.onChanged,
    this.onCompleted,
    this.hasError = false,
    this.enabled = true,
  });

  @override
  State<OtpCodeInput> createState() => OtpCodeInputState();
}

class OtpCodeInputState extends State<OtpCodeInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final List<FocusNode> _keyListenerNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
    // NEDEN: build() içinde FocusNode yaratmak her rebuild'de leak yapar, kutu başına tek kez yaratılır.
    _keyListenerNodes =
        List.generate(widget.length, (_) => FocusNode(skipTraversal: true));
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    for (final node in _keyListenerNodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// Tüm kutuları temizler ve ilk kutuya odaklanır.
  void clear() {
    for (final controller in _controllers) {
      controller.clear();
    }
    if (_focusNodes.isNotEmpty) {
      _focusNodes[0].requestFocus();
    }
    widget.onChanged('');
  }

  /// Güncel 6 haneli kodu birleştirip döner.
  String get _currentCode {
    return _controllers.map((c) => c.text).join();
  }

  /// Panodan yapıştırılan kodu veya manuel girişi işler.
  void _handleChanged(int index, String value) {
    if (value.isEmpty) {
      widget.onChanged(_currentCode);
      return;
    }

    // NEDEN: Kullanıcı 6 haneli kodu panodan yapıştırdığında (örn: SMS/Mail kopyala)
    // tüm kutular tek seferde doldurulmalıdır.
    if (value.length > 1) {
      final cleanDigits = value.replaceAll(RegExp(r'[^0-9]'), '');
      for (int i = 0; i < widget.length; i++) {
        if (i < cleanDigits.length) {
          _controllers[i].text = cleanDigits[i];
        }
      }
      final lastIndex = cleanDigits.length.clamp(0, widget.length - 1);
      _focusNodes[lastIndex].requestFocus();

      final fullCode = _currentCode;
      widget.onChanged(fullCode);
      if (fullCode.length == widget.length) {
        widget.onCompleted?.call(fullCode);
      }
      return;
    }

    // Tek karakter girildiğinde sonraki kutuya geç
    _controllers[index].text = value;
    final fullCode = _currentCode;
    widget.onChanged(fullCode);

    if (index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else {
      _focusNodes[index].unfocus();
      if (fullCode.length == widget.length) {
        widget.onCompleted?.call(fullCode);
      }
    }
  }

  /// Geri tuşuna basıldığında önceki kutuya dönme mantığı.
  void _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _focusNodes[index - 1].requestFocus();
      _controllers[index - 1].clear();
      widget.onChanged(_currentCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (index) {
        return _buildDigitBox(index);
      }),
    );
  }

  Widget _buildDigitBox(int index) {
    final controller = _controllers[index];
    final focusNode = _focusNodes[index];

    // NEDEN: Kutular arası orantılı boşluk ve ekran genişliğine göre esnek kare yapı.
    return SizedBox(
      width: 46,
      height: 56,
      child: KeyboardListener(
        focusNode: _keyListenerNodes[index],
        onKeyEvent: (event) => _handleKeyEvent(index, event),
        child: AnimatedBuilder(
          animation: focusNode,
          builder: (context, _) {
            final isFocused = focusNode.hasFocus;
            final hasValue = controller.text.isNotEmpty;

            Color borderColor = AppColors.borderSoft;
            if (widget.hasError) {
              borderColor = AppColors.errorRed;
            } else if (isFocused) {
              borderColor = AppColors.sagePrimary;
            } else if (hasValue) {
              borderColor = AppColors.sagePrimary.withValues(alpha: 0.6);
            }

            return Container(
              decoration: BoxDecoration(
                color: isFocused
                    ? AppColors.surfaceWhite
                    : AppColors.surfaceWhite.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: borderColor,
                  width: isFocused || widget.hasError ? 1.8 : 1.2,
                ),
                boxShadow: isFocused
                    ? [
                        BoxShadow(
                          color: AppColors.sagePrimary.withValues(alpha: 0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: widget.enabled,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6, // Yapıştırma için max 6 izin verilir, handler dağıtır
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: AppTypography.displayMedium.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: widget.hasError
                        ? AppColors.errorRed
                        : AppColors.textEspresso,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (val) => _handleChanged(index, val),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
