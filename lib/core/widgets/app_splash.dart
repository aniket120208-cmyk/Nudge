import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'nudge_glyph.dart';

class AppSplash extends StatefulWidget {
  const AppSplash({super.key});

  @override
  State<AppSplash> createState() => _AppSplashState();
}

class _AppSplashState extends State<AppSplash> with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();

  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0, 0.45, curve: Curves.easeOut),
  );

  late final Animation<double> _logoScale = Tween<double>(begin: 0.8, end: 1)
      .animate(
        CurvedAnimation(
          parent: _entrance,
          curve: const Interval(0, 0.6, curve: Curves.easeOutBack),
        ),
      );

  late final Animation<double> _wordFade = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.28, 0.75, curve: Curves.easeOut),
  );

  late final Animation<Offset> _wordSlide = Tween<Offset>(
    begin: const Offset(0, 0.4),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.28, 0.8, curve: Curves.easeOutCubic),
    ),
  );

  late final Animation<double> _tagFade = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.5, 1, curve: Curves.easeOut),
  );

  late final Animation<double> _indicatorFade = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.65, 1, curve: Curves.easeOut),
  );

  double get _phase => _loop.value * 2 * math.pi;

  double get _pulse => (math.sin(_phase * 2 - math.pi / 2) + 1) / 2;

  @override
  void dispose() {
    _entrance.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: Listenable.merge([_entrance, _loop]),
        builder: (context, _) {
          return Stack(
            children: [
              Positioned(
                top: -110 + math.sin(_phase) * 10,
                left: -90 + math.cos(_phase) * 12,
                child: _Glow(
                  size: 300,
                  color: AppColors.primary.withAlpha(18),
                ),
              ),
              Positioned(
                bottom: -130 + math.cos(_phase + 1.2) * 14,
                right: -100 + math.sin(_phase + 0.6) * 12,
                child: _Glow(
                  size: 340,
                  color: AppColors.isDark
                      ? AppColors.primary.withAlpha(14)
                      : AppColors.primarySoft,
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: SizedBox(
                          width: 168,
                          height: 168,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Opacity(
                                opacity: (1 - _pulse) * 0.5,
                                child: Transform.scale(
                                  scale: 0.86 + _pulse * 0.34,
                                  child: Container(
                                    width: 132,
                                    height: 132,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.primary.withAlpha(80),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Opacity(
                                opacity: _pulse * 0.35,
                                child: Transform.scale(
                                  scale: 0.7 + _pulse * 0.16,
                                  child: Container(
                                    width: 120,
                                    height: 120,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.primary.withAlpha(24),
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      const Color(0xFF3D2DCD),
                                      AppColors.primary,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withAlpha(90),
                                      blurRadius: 28,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: NudgeGlyph(size: 54),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FadeTransition(
                      opacity: _wordFade,
                      child: SlideTransition(
                        position: _wordSlide,
                        child: Text(
                          'Nudge',
                          style: AppTheme.heading(size: 36),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeTransition(
                      opacity: _tagFade,
                      child: Text(
                        'Collect feedback, effortlessly',
                        style: AppTheme.body(size: 14),
                      ),
                    ),
                    const SizedBox(height: 44),
                    FadeTransition(
                      opacity: _indicatorFade,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(3, (index) {
                          final wave =
                              math.sin(_phase * 1.4 - index * 1.1) * 0.5 + 0.5;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withAlpha(
                                60 + (wave * 160).round(),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withAlpha(0)],
          stops: const [0.1, 1],
        ),
      ),
    );
  }
}
