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
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: Text(
                    'Collect feedback, effortlessly',
                    style: AppTheme.body(size: 14, color: AppColors.textPrimary),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 250),
                      offset: Offset(0, 32),
                      child: _IllustrationCard(),
                    ),
                  ),
                ),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 450),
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
                  delay: const Duration(milliseconds: 550),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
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
  const _IllustrationCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(14),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: const ColoredBox(
          color: AppColors.illustrationBackground,
          child: SizedBox(
            height: 240,
            width: double.infinity,
            child: FeedbackIllustration(),
          ),
        ),
      ),
    );
  }
}
