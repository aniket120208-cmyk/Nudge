import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/google_mark.dart';
import '../../../core/widgets/primary_button.dart';
import '../bloc/auth_bloc.dart';
import 'widgets/feedback_illustration.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) => current is AuthFailure,
      listener: (context, state) {
        final failure = state as AuthFailure;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failure.message)));
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              children: [
                const FadeSlideIn(child: BrandMark()),
                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 90),
                  offset: const Offset(0, 18),
                  child: Text(
                    'Collect feedback,\neffortlessly',
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(size: 30),
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 170),
                  offset: const Offset(0, 16),
                  child: Text(
                    'A calm home for feedback that matters.',
                    textAlign: TextAlign.center,
                    style: AppTheme.body(
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 260),
                      offset: const Offset(0, 36),
                      beginScale: 0.94,
                      child: _IllustrationCard(key: ValueKey(brightness)),
                    ),
                  ),
                ),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 420),
                  offset: const Offset(0, 20),
                  child: BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return PrimaryButton(
                        label: 'Continue with Google',
                        outlined: true,
                        isLoading: state is AuthLoading,
                        leading: const GoogleMark(),
                        onPressed: () => context
                            .read<AuthBloc>()
                            .add(const AuthSignInRequested()),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 520),
                  offset: const Offset(0, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Only the device owner can sign in.',
                        style: AppTheme.body(size: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IllustrationCard extends StatelessWidget {
  const _IllustrationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(20),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 264,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppColors.isDark
                  ? const [Color(0xFF201D33), Color(0xFF171523)]
                  : const [Color(0xFFF4F2FE), Color(0xFFFBFAFF)],
            ),
          ),
          child: const FeedbackIllustration(),
        ),
      ),
    );
  }
}
