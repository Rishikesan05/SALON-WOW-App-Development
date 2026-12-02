import 'package:flutter/material.dart';

/// Shared 12x12 white arrow vector matching Figma assets (`assets/icons/arrow_right.svg`).
class ArrowRightIcon extends StatelessWidget {
  final Color color;
  final double size;

  const ArrowRightIcon({
    super.key,
    this.color = Colors.white,
    this.size = 12,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ArrowRightPainter(color),
    );
  }
}

class _ArrowRightPainter extends CustomPainter {
  final Color color;

  const _ArrowRightPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 12.0;
    final sy = size.height / 12.0;

    final path = Path()
      ..moveTo(9.13125 * sx, 6.75 * sy)
      ..lineTo(0, 6.75 * sy)
      ..lineTo(0, 5.25 * sy)
      ..lineTo(9.13125 * sx, 5.25 * sy)
      ..lineTo(4.93125 * sx, 1.05 * sy)
      ..lineTo(6 * sx, 0)
      ..lineTo(12 * sx, 6 * sy)
      ..lineTo(6 * sx, 12 * sy)
      ..lineTo(4.93125 * sx, 10.95 * sy)
      ..lineTo(9.13125 * sx, 6.75 * sy)
      ..close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowRightPainter oldDelegate) =>
      oldDelegate.color != color;
}
