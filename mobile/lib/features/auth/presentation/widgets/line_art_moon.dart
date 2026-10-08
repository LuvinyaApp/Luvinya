// Dosya: lib/features/auth/presentation/widgets/line_art_moon.dart
// Amaç: Minimalist ve ince çizgili ay sembolü çizimi (Harici asset bağımlılığı olmadan).
// Backend bağı: Yok (UI Vektör Çizimi).
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// İnce çizgili, minimalist hilal sembolü widget'ı.
class LineArtMoon extends StatelessWidget {
  final double size;
  final Color color;
  final double strokeWidth;

  const LineArtMoon({
    super.key,
    this.size = 48,
    this.color = AppColors.sagePrimary,
    this.strokeWidth = 1.4,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CrescentMoonPainter(
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

/// Matematiksel olarak saf hilal yayı çizen CustomPainter.
class _CrescentMoonPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _CrescentMoonPainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final center = Offset(size.width * 0.5, size.height * 0.5);
    final outerRadius = size.width * 0.42;

    // Hilal dış çember yayı ve iç kavis yolu
    final path = Path();
    
    // Dış yay (Saat yönünde 45 dereceden 270 dereceye)
    final outerRect = Rect.fromCircle(center: center, radius: outerRadius);
    path.addArc(outerRect, -0.6 * pi, 1.4 * pi);

    // İç kavis noktası
    final innerCenter = Offset(size.width * 0.65, size.height * 0.48);
    final innerRadius = size.width * 0.36;
    final innerRect = Rect.fromCircle(center: innerCenter, radius: innerRadius);
    
    final innerPath = Path();
    innerPath.addArc(innerRect, -0.5 * pi, 1.2 * pi);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CrescentMoonPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}
