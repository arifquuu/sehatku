import 'package:flutter/material.dart';

import '../theme/sehatku_theme.dart';

/// Vector brand mark combining a rounded clinical shield with a subtle pulse line.
class SehatKuBrandMark extends StatelessWidget {
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool showBorder;

  const SehatKuBrandMark({
    super.key,
    this.size = 44,
    this.backgroundColor,
    this.foregroundColor,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? SehatKuColors.primaryDark;
    final fg = foregroundColor ?? Colors.white;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: showBorder
            ? Border.all(color: Colors.white.withValues(alpha: 0.24), width: 1.2)
            : null,
      ),
      child: CustomPaint(
        painter: _BrandCrossPulsePainter(color: fg),
      ),
    );
  }
}

class _BrandCrossPulsePainter extends CustomPainter {
  final Color color;

  const _BrandCrossPulsePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final crossPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final armThick = w * 0.19;
    final armSpan = w * 0.56;
    final r = Radius.circular(w * 0.055);

    final vRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w / 2, h / 2),
        width: armThick,
        height: armSpan,
      ),
      r,
    );
    final hRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w / 2, h / 2),
        width: armSpan,
        height: armThick,
      ),
      r,
    );
    canvas.drawRRect(vRect, crossPaint);
    canvas.drawRRect(hRect, crossPaint);

    // Subtle heartbeat cutout across the center bar.
    final pulsePaint = Paint()
      ..color = const Color(0xFF08554F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.05).clamp(1.4, 2.8)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pulse = Path()
      ..moveTo(w * 0.25, h * 0.52)
      ..lineTo(w * 0.39, h * 0.52)
      ..lineTo(w * 0.45, h * 0.41)
      ..lineTo(w * 0.52, h * 0.61)
      ..lineTo(w * 0.58, h * 0.52)
      ..lineTo(w * 0.75, h * 0.52);

    canvas.drawPath(pulse, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant _BrandCrossPulsePainter oldDelegate) =>
      oldDelegate.color != color;
}
