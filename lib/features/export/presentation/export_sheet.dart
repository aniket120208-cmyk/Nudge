import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/services/biometric_service.dart';
import '../bloc/export_bloc.dart';

Future<void> showExportSheet(BuildContext context) {
  final bloc = context.read<ExportBloc>()..add(const ExportReset());
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(value: bloc, child: const ExportSheet()),
  );
}

class ExportSheet extends StatelessWidget {
  const ExportSheet({super.key});

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        24 + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.file_download_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Export Feedback', style: AppTheme.heading(size: 20)),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BlocBuilder<ExportBloc, ExportState>(
            builder: (context, state) {
              return AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: KeyedSubtree(
                    key: ValueKey(state.status),
                    child: _SheetBody(state: state),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.state});

  final ExportState state;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      ExportStatus.idle || ExportStatus.failure => _Prompt(state: state),
      ExportStatus.authenticating =>
        const _Progress(label: 'Waiting for verification...'),
      ExportStatus.exporting => const _Progress(label: 'Exporting feedback...'),
      ExportStatus.success => _Success(state: state),
    };
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({required this.state});

  final ExportState state;

  @override
  Widget build(BuildContext context) {
    final failed = state.status == ExportStatus.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          failed
              ? (state.message ?? 'Export failed')
              : 'Verify your identity to export all feedback as CSV',
          style: AppTheme.body(
            size: 14,
            color: failed ? AppColors.error : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Verify with Fingerprint',
          leading: const Icon(Icons.fingerprint, color: Colors.white, size: 22),
          onPressed: () => context.read<ExportBloc>().add(
                const ExportRequested(method: AuthenticationMethod.biometric),
              ),
        ),
        const SizedBox(height: 6),
        Center(
          child: TextButton(
            onPressed: () => context.read<ExportBloc>().add(
                  const ExportRequested(
                    method: AuthenticationMethod.deviceCredential,
                  ),
                ),
            child: Text(
              'Use device password',
              style: AppTheme.body(
                size: 14,
                weight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          SizedBox(
            width: 34,
            height: 34,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(label, style: AppTheme.body(size: 14)),
        ],
      ),
    );
  }
}

class _Success extends StatelessWidget {
  const _Success({required this.state});

  final ExportState state;

  @override
  Widget build(BuildContext context) {
    final noun = state.count == 1 ? 'entry' : 'entries';
    return Column(
      children: [
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(scale: value, child: child);
          },
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, color: AppColors.success, size: 34),
          ),
        ),
        const SizedBox(height: 16),
        Text('Export complete', style: AppTheme.heading(size: 18)),
        const SizedBox(height: 6),
        Text(
          '${state.count} $noun saved to ${state.location}',
          textAlign: TextAlign.center,
          style: AppTheme.body(size: 13),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Done',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
