import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class AnimatedCheck extends StatefulWidget {
  const AnimatedCheck({super.key});

  @override
  State<AnimatedCheck> createState() => _AnimatedCheckState();
}

class _AnimatedCheckState extends State<AnimatedCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  late final Animation<double> _pop = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
  );
  late final Animation<double> _draw = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.45, 1.0, curve: Curves.easeOutCubic),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return SizedBox(
      width: 170,
      height: 170,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final pop = _pop.value;
          final draw = _draw.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: pop,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: AppColors.successSoft,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Transform.scale(
                scale: pop,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: CustomPaint(painter: _CheckPainter(draw)),
                ),
              ),
              _Dot(
                alignment: const Alignment(-0.8, -0.7),
                size: 10,
                color: const Color(0xFF9B8FE8),
                progress: draw,
              ),
              _Dot(
                alignment: const Alignment(0.85, -0.6),
                size: 8,
                color: AppColors.success,
                progress: draw,
              ),
              _Dot(
                alignment: const Alignment(-0.7, 0.8),
                size: 8,
                color: AppColors.success,
                progress: draw,
              ),
              _Dot(
                alignment: const Alignment(0.75, 0.75),
                size: 10,
                color: const Color(0xFFB7B0F0),
                progress: draw,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.alignment,
    required this.size,
    required this.color,
    required this.progress,
  });

  final Alignment alignment;
  final double size;
  final Color color;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Opacity(
        opacity: progress.clamp(0.0, 1.0).toDouble(),
        child: Transform.scale(
          scale: progress,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.36);
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
