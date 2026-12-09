import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

class FeedbackIllustration extends StatefulWidget {
  const FeedbackIllustration({super.key});

  @override
  State<FeedbackIllustration> createState() => _FeedbackIllustrationState();
}

class _FeedbackIllustrationState extends State<FeedbackIllustration>
    with TickerProviderStateMixin {
  static const Color _star = Color(0xFFF4B740);
  static const Color _accent = Color(0xFFE2557B);

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..forward();

  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  late final Animation<double> _cardFade = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0, 0.6, curve: Curves.easeOut),
  );

  late final Animation<double> _badgeReveal = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.3, 0.85, curve: Curves.easeOutBack),
  );

  late final Animation<double> _chipReveal = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.4, 0.95, curve: Curves.easeOutBack),
  );

  late final Animation<double> _avatarReveal = CurvedAnimation(
    parent: _entrance,
    curve: const Interval(0.5, 1, curve: Curves.easeOutBack),
  );

  double _wave(double phase) =>
      math.sin((_loop.value + phase) * 2 * math.pi);

  @override
  void dispose() {
    _entrance.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_entrance, _loop]),
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final centerX = width / 2;
            final centerY = height / 2;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: centerX - 130 + math.cos(_loop.value * math.pi) * 8,
                  top: centerY - 90 + _wave(0.2) * 6,
                  child: _Glow(
                    size: 230,
                    color: AppColors.isDark
                        ? AppColors.primary
                        : AppColors.primarySoft,
                  ),
                ),
                Positioned(
                  right: centerX - 120 + math.sin(_loop.value * math.pi) * 8,
                  bottom: centerY - 100 + _wave(0.6) * 6,
                  child: _Glow(
                    size: 180,
                    color: AppColors.isDark
                        ? AppColors.success
                        : AppColors.successSoft,
                  ),
                ),
                Center(
                  child: Transform.translate(
                    offset: Offset(0, _wave(0.15) * 5),
                    child: Transform.rotate(
                      angle: 0.085 + _wave(0.35) * 0.012,
                      child: FadeTransition(
                        opacity: _cardFade,
                        child: const _BackCard(),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Transform.translate(
                    offset: Offset(0, _wave(0.45) * 6),
                    child: Transform.rotate(
                      angle: -0.03 + _wave(0.7) * 0.01,
                      child: FadeTransition(
                        opacity: _cardFade,
                        child: const _FeedbackCard(),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: centerX - 146,
                  top: centerY - 78 + _wave(0.55) * 7,
                  child: _Reveal(
                    animation: _badgeReveal,
                    child: const _CheckBadge(),
                  ),
                ),
                Positioned(
                  right: centerX - 132,
                  top: centerY - 86 + _wave(0.8) * 6,
                  child: _Reveal(
                    animation: _chipReveal,
                    child: const _RatingChip(star: _star),
                  ),
                ),
                Positioned(
                  right: centerX - 140,
                  bottom: centerY - 82 + _wave(0.05) * 6,
                  child: _Reveal(
                    animation: _avatarReveal,
                    child: const _AvatarStack(),
                  ),
                ),
                Positioned(
                  left: centerX - 128,
                  bottom: centerY - 66 + _wave(0.9) * 5,
                  child: _Reveal(
                    animation: _chipReveal,
                    child: const _IconBubble(
                      color: _accent,
                      icon: Icons.favorite_rounded,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.6, end: 1).animate(animation),
        child: child,
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 228,
      height: 144,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(30),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF5B4BE0), Color(0xFF1F0E90)],
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 9),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bar(width: 74, height: 7, color: AppColors.border),
                  const SizedBox(height: 5),
                  _Bar(
                    width: 48,
                    height: 5,
                    color: AppColors.border.withAlpha(150),
                  ),
                ],
              ),
              const Spacer(),
              Icon(
                Icons.more_horiz_rounded,
                size: 16,
                color: AppColors.border,
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: List.generate(
              5,
              (index) => const Padding(
                padding: EdgeInsets.only(right: 2),
                child: Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: Color(0xFFF4B740),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _Bar(width: 176, height: 6, color: AppColors.border),
          const SizedBox(height: 6),
          _Bar(width: 138, height: 6, color: AppColors.border),
          const Spacer(),
          _Bar(width: 58, height: 6, color: AppColors.border),
        ],
      ),
    );
  }
}

class _BackCard extends StatelessWidget {
  const _BackCard();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(20, -14),
      child: Container(
        width: 206,
        height: 128,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppColors.isDark
                ? const [Color(0xFF2E2A4D), Color(0xFF252143)]
                : const [Color(0xFFEDE9FD), Color(0xFFE3DEFA)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: AppColors.isDark
                ? const Color(0xFF3A3560)
                : const Color(0xFFDDD6F7),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(160),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 90,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(120),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF34C88A), Color(0xFF1FA970)],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withAlpha(70),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(Icons.check_rounded, color: Colors.white, size: 24),
    );
  }
}

class _RatingChip extends StatelessWidget {
  const _RatingChip({required this.star});

  final Color star;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(24),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 15, color: star),
          const SizedBox(width: 5),
          Text(
            '4.9',
            style: AppTheme.body(
              size: 12,
              weight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      height: 34,
      child: Stack(
        children: [
          Positioned(
            right: 0,
            child: _Avatar(
              color: AppColors.primarySoft,
              iconColor: AppColors.primary,
              icon: Icons.sentiment_satisfied_alt_rounded,
            ),
          ),
          Positioned(
            left: 0,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF5B4BE0), Color(0xFF1F0E90)],
                ),
                border: Border.all(color: AppColors.surface, width: 2),
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.color,
    required this.iconColor,
    required this.icon,
  });

  final Color color;
  final Color iconColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: AppColors.surface, width: 2),
      ),
      child: Icon(icon, size: 17, color: iconColor),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(45),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, size: 16, color: color),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.height, required this.color});

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height / 2),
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
    final dark = AppColors.isDark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withAlpha(dark ? 30 : 220),
            color.withAlpha(0),
          ],
          stops: dark ? const [0, 1] : const [0.05, 1],
        ),
      ),
    );
  }
}
