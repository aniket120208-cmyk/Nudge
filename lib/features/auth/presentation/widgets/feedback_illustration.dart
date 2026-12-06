import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class FeedbackIllustration extends StatefulWidget {
  const FeedbackIllustration({super.key});

  @override
  State<FeedbackIllustration> createState() => _FeedbackIllustrationState();
}

class _FeedbackIllustrationState extends State<FeedbackIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _float(double phase, double amplitude) {
    return math.sin((_controller.value + phase) * 2 * math.pi) * amplitude;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          children: [
            Align(
              alignment: const Alignment(-0.78, 0.55),
              child: Transform.translate(
                offset: Offset(0, _float(0.3, 4)),
                child: const CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.primarySoft,
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Transform.translate(
                offset: Offset(0, _float(0, 6)),
                child: const _Phone(),
              ),
            ),
            Align(
              alignment: const Alignment(-0.62, -0.62),
              child: Transform.translate(
                offset: Offset(0, _float(0.15, 5)),
                child: const _StarsBubble(),
              ),
            ),
            Align(
              alignment: const Alignment(0.02, -0.86),
              child: Transform.translate(
                offset: Offset(0, _float(0.45, 4)),
                child: const _IconBubble(icon: Icons.notifications_none),
              ),
            ),
            Align(
              alignment: const Alignment(0.62, -0.5),
              child: Transform.translate(
                offset: Offset(0, _float(0.6, 6)),
                child: const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFFD6D3F7),
                  child: Icon(Icons.check, color: AppColors.phoneOuter, size: 28),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0.72, 0.1),
              child: Transform.translate(
                offset: Offset(0, _float(0.8, 5)),
                child: const _IconBubble(icon: Icons.more_horiz),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 156,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.phoneOuter,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.phoneOuter.withAlpha(70),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.phoneInner,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _eye(),
                const SizedBox(width: 18),
                _eye(),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: 18,
              height: 9,
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.white, width: 2.2),
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(9)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _eye() {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
    );
  }
}

class _StarsBubble extends StatelessWidget {
  const _StarsBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.phoneOuter,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_border, size: 11, color: Colors.white),
          Icon(Icons.star_border, size: 11, color: Colors.white),
          Icon(Icons.star_border, size: 11, color: Colors.white),
        ],
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.phoneInner,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 14, color: Colors.white),
    );
  }
}
