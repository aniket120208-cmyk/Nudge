import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../feedback/presentation/user_details_screen.dart';
import '../bloc/auth_bloc.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: switch (state) {
            AuthAuthenticated() =>
              const UserDetailsScreen(key: ValueKey('details')),
            AuthInitial() => const _Splash(key: ValueKey('splash')),
            _ => const LoginScreen(key: ValueKey('login')),
          },
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: FadeSlideIn(
          offset: Offset(0, 12),
          child: BrandMark(),
        ),
      ),
    );
  }
}
