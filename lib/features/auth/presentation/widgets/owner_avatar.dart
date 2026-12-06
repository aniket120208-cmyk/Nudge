import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../feedback/bloc/feedback_form_bloc.dart';
import '../../bloc/auth_bloc.dart';

enum _AvatarAction { signOut }

class OwnerAvatar extends StatelessWidget {
  const OwnerAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        final initial = (user != null && user.name.isNotEmpty)
            ? user.name[0].toUpperCase()
            : 'U';
        final photoUrl = user?.photoUrl;

        return PopupMenuButton<_AvatarAction>(
          tooltip: 'Account',
          offset: const Offset(0, 48),
          color: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onSelected: (_) {
            context.read<FeedbackFormBloc>().add(const FormReset());
            context.read<AuthBloc>().add(const AuthSignOutRequested());
          },
          itemBuilder: (context) => [
            PopupMenuItem<_AvatarAction>(
              enabled: false,
              child: Text(
                user?.email ?? '',
                style: AppTheme.body(size: 13, color: AppColors.textSecondary),
              ),
            ),
            PopupMenuItem<_AvatarAction>(
              value: _AvatarAction.signOut,
              child: Row(
                children: [
                  const Icon(Icons.logout, size: 18, color: AppColors.textPrimary),
                  const SizedBox(width: 10),
                  Text(
                    'Sign out',
                    style: AppTheme.body(
                      size: 14,
                      weight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: ClipOval(
              child: photoUrl == null
                  ? _Initial(initial: initial)
                  : Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _Initial(initial: initial),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: AppTheme.heading(size: 16, color: AppColors.primary),
      ),
    );
  }
}
