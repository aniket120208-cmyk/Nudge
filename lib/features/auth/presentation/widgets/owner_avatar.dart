import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../feedback/bloc/feedback_form_bloc.dart';
import '../../bloc/auth_bloc.dart';

enum _AvatarAction { themeSystem, themeLight, themeDark, signOut }

Future<bool?> _confirmSignOut(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign out?', style: AppTheme.heading(size: 18)),
        content: Text(
          'You will need to sign in with Google again to access your feedback.',
          style: AppTheme.body(size: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Cancel',
              style: AppTheme.body(
                size: 14,
                weight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Sign out',
              style: AppTheme.body(
                size: 14,
                weight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      );
    },
  );
}

class OwnerAvatar extends StatelessWidget {
  const OwnerAvatar({super.key});

  PopupMenuItem<_AvatarAction> _themeOption(
    BuildContext context, {
    required _AvatarAction action,
    required IconData icon,
    required String label,
    required ThemeMode mode,
  }) {
    final selected = ThemeScope.of(context).mode == mode;
    return PopupMenuItem<_AvatarAction>(
      value: action,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppTheme.body(
                size: 14,
                weight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
          if (selected)
            Icon(Icons.check_rounded, size: 18, color: AppColors.primary),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        final initial = (user != null && user.name.isNotEmpty)
            ? user.name[0].toUpperCase()
            : 'U';
        final photoUrl = user?.photoUrl;
        final themeController = ThemeScope.of(context);

        return PopupMenuButton<_AvatarAction>(
          tooltip: 'Account',
          offset: const Offset(0, 48),
          color: AppColors.surface,
          constraints: const BoxConstraints(minWidth: 230),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onSelected: (action) async {
            switch (action) {
              case _AvatarAction.themeSystem:
                await themeController.setMode(ThemeMode.system);
                break;
              case _AvatarAction.themeLight:
                await themeController.setMode(ThemeMode.light);
                break;
              case _AvatarAction.themeDark:
                await themeController.setMode(ThemeMode.dark);
                break;
              case _AvatarAction.signOut:
                final confirmed = await _confirmSignOut(context);
                if (confirmed != true || !context.mounted) return;
                context.read<FeedbackFormBloc>().add(const FormReset());
                context.read<AuthBloc>().add(const AuthSignOutRequested());
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem<_AvatarAction>(
              enabled: false,
              child: Text(
                user?.email ?? '',
                style: AppTheme.body(size: 13, color: AppColors.textSecondary),
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem<_AvatarAction>(
              enabled: false,
              height: 28,
              child: Text(
                'APPEARANCE',
                style: AppTheme.body(
                  size: 10,
                  weight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            _themeOption(
              context,
              action: _AvatarAction.themeSystem,
              icon: Icons.brightness_auto_rounded,
              label: 'System default',
              mode: ThemeMode.system,
            ),
            _themeOption(
              context,
              action: _AvatarAction.themeLight,
              icon: Icons.light_mode_rounded,
              label: 'Light',
              mode: ThemeMode.light,
            ),
            _themeOption(
              context,
              action: _AvatarAction.themeDark,
              icon: Icons.dark_mode_rounded,
              label: 'Dark',
              mode: ThemeMode.dark,
            ),
            const PopupMenuDivider(),
            PopupMenuItem<_AvatarAction>(
              value: _AvatarAction.signOut,
              child: Row(
                children: [
                  Icon(Icons.logout, size: 18, color: AppColors.textPrimary),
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
