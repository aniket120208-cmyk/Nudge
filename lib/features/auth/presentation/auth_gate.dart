import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/app_splash.dart';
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
          duration: const Duration(milliseconds: 600),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: switch (state) {
            AuthAuthenticated() =>
              const UserDetailsScreen(key: ValueKey('details')),
            AuthInitial() => const AppSplash(key: ValueKey('splash')),
            _ => const LoginScreen(key: ValueKey('login')),
          },
        );
      },
    );
  }
}
