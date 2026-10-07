// Dosya: lib/features/auth/presentation/widgets/minimal_button.dart
// Amaç: Warm Ceramic tasarım diline uygun birincil (adaçayı) ve ikincil buton bileşeni.
// Backend bağı: Form gönderimi ve sayfa geçişleri.
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Minimalist buton varyantları.
enum MinimalButtonVariant {
  primary, // Mat Adaçayı Yeşili dolgulu
  outlined, // İnce çerçeveli şeffaf
}

/// Yüklenme (loading) animasyonu destekleyen minimalist buton.
class MinimalButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final MinimalButtonVariant variant;
  final double? width;

  const MinimalButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.variant = MinimalButtonVariant.primary,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == MinimalButtonVariant.primary;

    return SizedBox(
      width: width,
      height: 48,
      child: isPrimary
          ? ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sagePrimary,
                disabledBackgroundColor: AppColors.sagePrimary.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _buildChild(AppColors.surfaceWhite),
            )
          : OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.borderSoft, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Colors.transparent,
              ),
              child: _buildChild(AppColors.textEspresso),
            ),
    );
  }

  Widget _buildChild(Color textColor) {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(textColor),
        ),
      );
    }
    return Text(
      text,
      style: AppTypography.buttonText.copyWith(color: textColor),
    );
  }
}
