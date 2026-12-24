import 'package:flutter/material.dart';

import '../theme/sehatku_theme.dart';

/// Boarding-pass style container with side notches and a dashed perforation line.
class ClinicTicketCard extends StatelessWidget {
  final Widget header;
  final Widget body;
  final Color? headerColor;
  final double borderRadius;
  final double notchRadius;

  const ClinicTicketCard({
    super.key,
    required this.header,
    required this.body,
    this.headerColor,
    this.borderRadius = 20,
    this.notchRadius = 11,
  });

  @override
  Widget build(BuildContext context) {
    final border = SehatKuColors.borderColor(context);
    final surface = SehatKuColors.surfaceCard(context);
    final topColor = headerColor ?? SehatKuColors.primaryDark;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: SehatKuColors.isDark(context) ? 0.28 : 0.06,
            ),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: topColor,
              child: header,
            ),
            SizedBox(
              height: notchRadius * 2,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _TicketPerforationPainter(
                        lineColor: border,
                        notchColor: Theme.of(context).scaffoldBackgroundColor,
                        notchBorderColor: border,
                        notchRadius: notchRadius,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            body,
          ],
        ),
      ),
    );
  }
}

class _TicketPerforationPainter extends CustomPainter {
  final Color lineColor;
  final Color notchColor;
  final Color notchBorderColor;
  final double notchRadius;

  const _TicketPerforationPainter({
    required this.lineColor,
    required this.notchColor,
    required this.notchBorderColor,
    required this.notchRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final dashPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    const dashWidth = 6.0;
    const dashSpace = 6.0;
    var x = notchRadius + 8;
    final maxX = size.width - notchRadius - 8;
    while (x < maxX) {
      canvas.drawLine(
        Offset(x, midY),
        Offset((x + dashWidth).clamp(0, maxX), midY),
        dashPaint,
      );
      x += dashWidth + dashSpace;
    }

    final fillPaint = Paint()..color = notchColor;
    final ringPaint = Paint()
      ..color = notchBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(Offset(0, midY), notchRadius, fillPaint);
    canvas.drawCircle(Offset(0, midY), notchRadius, ringPaint);
    canvas.drawCircle(Offset(size.width, midY), notchRadius, fillPaint);
    canvas.drawCircle(Offset(size.width, midY), notchRadius, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _TicketPerforationPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.notchColor != notchColor ||
      oldDelegate.notchRadius != notchRadius;
}
