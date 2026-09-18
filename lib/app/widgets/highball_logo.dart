import 'package:flutter/material.dart';

/// Splash logo: a highball glass with fizzing bubbles, drawn as line art.
///
/// The shape is defined on a 100x100 canvas and scaled to [size]. [color] is
/// used for both the outline and the bubbles.
class HighballLogo extends StatelessWidget {
  const HighballLogo({super.key, this.size = 96, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _HighballPainter(color: color)),
    );
  }
}

class _HighballPainter extends CustomPainter {
  const _HighballPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas.scale(scale);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Glass body: rounded-bottom tumbler.
    final glass = Path()
      ..moveTo(36, 24)
      ..lineTo(64, 24)
      ..lineTo(64, 74)
      ..arcToPoint(
        const Offset(58, 80),
        radius: const Radius.circular(6),
        clockwise: true,
      )
      ..lineTo(42, 80)
      ..arcToPoint(
        const Offset(36, 74),
        radius: const Radius.circular(6),
        clockwise: true,
      )
      ..close();
    canvas.drawPath(glass, stroke);

    // Liquid surface line.
    canvas.drawLine(
      const Offset(36, 40),
      const Offset(64, 40),
      stroke..strokeWidth = 3,
    );

    // Fizzing bubbles.
    canvas.drawCircle(const Offset(45, 52), 3, fill);
    canvas.drawCircle(const Offset(55, 60), 2.5, fill);
    canvas.drawCircle(const Offset(48, 66), 2, fill);
  }

  @override
  bool shouldRepaint(_HighballPainter oldDelegate) =>
      oldDelegate.color != color;
}
