import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Custom geometric BuildCalc architectural emblem.
/// Combines a structural framing square, blueprint grid accent, and safety orange apex.
class BuildCalcLogo extends StatelessWidget {
  final double size;
  final bool darkSurface;

  const BuildCalcLogo({super.key, this.size = 64, this.darkSurface = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BuildCalcLogoPainter(darkSurface: darkSurface),
      ),
    );
  }
}

class _BuildCalcLogoPainter extends CustomPainter {
  final bool darkSurface;

  _BuildCalcLogoPainter({required this.darkSurface});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w * 0.24;

    // Base rounded architectural tile
    final bgPaint = Paint()
      ..color = darkSurface ? const Color(0xFF1E3A5F) : AppColors.primary
      ..style = PaintingStyle.fill;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(r),
    );
    canvas.drawRRect(rect, bgPaint);

    // Subtle blueprint inner border
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.022).clamp(1.0, 2.5);
    canvas.drawRRect(rect.deflate(w * 0.06), borderPaint);

    // Architectural roof / framing triangle in crisp white
    final strokeW = (w * 0.085).clamp(2.2, 8.0);
    final framePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final housePath = Path()
      ..moveTo(w * 0.24, h * 0.50)
      ..lineTo(w * 0.50, h * 0.25)
      ..lineTo(w * 0.76, h * 0.50)
      ..moveTo(w * 0.31, h * 0.45)
      ..lineTo(w * 0.31, h * 0.74)
      ..lineTo(w * 0.69, h * 0.74)
      ..lineTo(w * 0.69, h * 0.45);
    canvas.drawPath(housePath, framePaint);

    // Safety Orange precision measurement / L-square accent inside
    final accentPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW * 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final caliperPath = Path()
      ..moveTo(w * 0.43, h * 0.52)
      ..lineTo(w * 0.43, h * 0.64)
      ..lineTo(w * 0.58, h * 0.64);
    canvas.drawPath(caliperPath, accentPaint);

    // Precision node dot
    final dotPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.50, h * 0.25), strokeW * 0.55, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _BuildCalcLogoPainter oldDelegate) {
    return oldDelegate.darkSurface != darkSurface;
  }
}
