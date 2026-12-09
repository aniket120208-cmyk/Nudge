import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../bloc/feedback_form_bloc.dart';
import '../cubit/redirect_cubit.dart';
import 'widgets/animated_check.dart';

class ThankYouScreen extends StatelessWidget {
  const ThankYouScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return BlocProvider(
      create: (_) => RedirectCubit()..start(),
      child: BlocListener<RedirectCubit, int>(
        listenWhen: (previous, current) => current == 0,
        listener: (context, state) {
          context.read<FeedbackFormBloc>().add(const FormReset());
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        child: PopScope(
          canPop: false,
          child: Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AnimatedCheck(),
                      const SizedBox(height: 28),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 500),
                        child: Text('Thank You!', style: AppTheme.heading(size: 30)),
                      ),
                      const SizedBox(height: 10),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 620),
                        child: Text(
                          'Your feedback has been submitted successfully.',
                          textAlign: TextAlign.center,
                          style: AppTheme.body(size: 15),
                        ),
                      ),
                      const SizedBox(height: 32),
                      const FadeSlideIn(
                        delay: Duration(milliseconds: 760),
                        child: _RedirectIndicator(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RedirectIndicator extends StatelessWidget {
  const _RedirectIndicator();

  @override
  Widget build(BuildContext context) {
    final total = context.read<RedirectCubit>().seconds;
    return Column(
      children: [
        SizedBox(
          width: 170,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: Duration(seconds: total),
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 4,
                  color: AppColors.primary,
                  backgroundColor: AppColors.primarySoft,
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        BlocBuilder<RedirectCubit, int>(
          builder: (context, seconds) {
            final label = seconds <= 0
                ? 'Redirecting...'
                : 'Redirecting in $seconds ${seconds == 1 ? 'second' : 'seconds'}...';
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                label,
                key: ValueKey(label),
                style: AppTheme.body(size: 12),
              ),
            );
          },
        ),
      ],
    );
  }
}
