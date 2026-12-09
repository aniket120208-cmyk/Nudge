import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class NudgeGlyph extends StatelessWidget {
  const NudgeGlyph({
    super.key,
    this.size = 28,
    this.checkColor,
    this.bubbleColor = Colors.white,
  });

  final double size;
  final Color? checkColor;
  final Color bubbleColor;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _NudgeGlyphPainter(
        checkColor: checkColor ?? AppColors.primary,
        bubbleColor: bubbleColor,
      ),
    );
  }
}

class _NudgeGlyphPainter extends CustomPainter {
  const _NudgeGlyphPainter({
    required this.checkColor,
    required this.bubbleColor,
  });

  final Color checkColor;
  final Color bubbleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final fill = Paint()
      ..color = bubbleColor
      ..style = PaintingStyle.fill;

    final tail = Path()
      ..moveTo(s * 0.33, s * 0.66)
      ..lineTo(s * 0.24, s * 0.91)
      ..lineTo(s * 0.53, s * 0.66)
      ..close();

    final bubble = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.11, s * 0.18, s * 0.78, s * 0.52),
      Radius.circular(s * 0.16),
    );

    canvas.drawPath(tail, fill);
    canvas.drawRRect(bubble, fill);

    final check = Paint()
      ..color = checkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(s * 0.31, s * 0.44)
      ..lineTo(s * 0.43, s * 0.56)
      ..lineTo(s * 0.68, s * 0.31);

    canvas.drawPath(path, check);
  }

  @override
  bool shouldRepaint(_NudgeGlyphPainter oldDelegate) {
    return oldDelegate.checkColor != checkColor ||
        oldDelegate.bubbleColor != bubbleColor;
  }
}
