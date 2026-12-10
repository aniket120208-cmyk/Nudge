import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashed_border.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/step_header.dart';
import '../../../data/models/feedback_entry.dart';
import '../../../data/services/media_service.dart';
import '../bloc/feedback_form_bloc.dart';
import 'widgets/step_back_scope.dart';

class MediaCollectionScreen extends StatelessWidget {
  const MediaCollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return StepBackScope(
      child: MultiBlocListener(
        listeners: [
          BlocListener<FeedbackFormBloc, FeedbackFormState>(
            listenWhen: (previous, current) =>
                current.message != null && previous.message != current.message,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message!)));
              context.read<FeedbackFormBloc>().add(const FormMessageConsumed());
            },
          ),
          BlocListener<FeedbackFormBloc, FeedbackFormState>(
            listenWhen: (previous, current) =>
                previous.submitStatus != current.submitStatus &&
                current.submitStatus == SubmitStatus.success,
            listener: (context, state) =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.thanks),
          ),
        ],
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                children: [
                  const FadeSlideIn(
                    replayOnReveal: true,
                    child: StepHeader(
                      step: 3,
                      total: 3,
                      title: 'Add Screenshots or Videos',
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeSlideIn(
                            replayOnReveal: true,
                            delay: Duration(milliseconds: 150),
                            child: _UploadCard(),
                          ),
                          SizedBox(height: 24),
                          FadeSlideIn(
                            replayOnReveal: true,
                            delay: Duration(milliseconds: 280),
                            child: _AttachedMedia(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    replayOnReveal: true,
                    delay: const Duration(milliseconds: 400),
                    child: BlocBuilder<FeedbackFormBloc, FeedbackFormState>(
                      buildWhen: (previous, current) =>
                          previous.submitStatus != current.submitStatus,
                      builder: (context, state) {
                        final submitting =
                            state.submitStatus == SubmitStatus.submitting;
                        return Row(
                          children: [
                            Expanded(
                              child: PrimaryButton(
                                label: 'Back',
                                outlined: true,
                                leading: Icon(
                                  Icons.arrow_back,
                                  size: 20,
                                  color: AppColors.textPrimary,
                                ),
                                onPressed: submitting
                                    ? null
                                    : () => Navigator.of(context).maybePop(),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: PrimaryButton(
                                label: 'Submit',
                                isLoading: submitting,
                                trailing: const Icon(
                                  Icons.send_outlined,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                onPressed: () => context
                                    .read<FeedbackFormBloc>()
                                    .add(const FormSubmitted()),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UploadCard extends StatelessWidget {
  const _UploadCard();

  @override
  Widget build(BuildContext context) {
    return DashedBorder(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: BlocBuilder<FeedbackFormBloc, FeedbackFormState>(
          buildWhen: (previous, current) =>
              previous.isPicking != current.isPicking,
          builder: (context, state) {
            final bloc = context.read<FeedbackFormBloc>();
            return Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Attach visual context',
                  style: AppTheme.body(
                    size: 15,
                    weight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'PNG, JPG, or MP4 up to 25 MB',
                  style: AppTheme.body(size: 12),
                ),
                const SizedBox(height: 16),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: state.isPicking ? 0.5 : 1,
                  child: IgnorePointer(
                    ignoring: state.isPicking,
                    child: Column(
                      children: [
                        _SourceButton(
                          icon: Icons.photo_camera_outlined,
                          label: 'Take Photo',
                          onTap: () => bloc.add(
                            const FormMediaPickRequested(MediaPickSource.camera),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _SourceButton(
                          icon: Icons.photo_library_outlined,
                          label: 'Choose from Gallery',
                          onTap: () => bloc.add(
                            const FormMediaPickRequested(MediaPickSource.gallery),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _SourceButton(
                          icon: Icons.videocam_outlined,
                          label: 'Record Video',
                          onTap: () => bloc.add(
                            const FormMediaPickRequested(MediaPickSource.video),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: state.isPicking
                      ? Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(4),
                            ),
                            child: LinearProgressIndicator(
                              minHeight: 4,
                              color: AppColors.primary,
                              backgroundColor: AppColors.primarySoft,
                            ),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 50,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textPrimary),
              const SizedBox(width: 12),
              Text(
                label,
                style: AppTheme.body(
                  size: 14,
                  weight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachedMedia extends StatelessWidget {
  const _AttachedMedia();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedbackFormBloc, FeedbackFormState>(
      buildWhen: (previous, current) => previous.media != current.media,
      builder: (context, state) {
        final count = state.media.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Attached media',
                    style: AppTheme.body(
                      size: 13,
                      weight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    '$count ${count == 1 ? 'file' : 'files'}',
                    key: ValueKey(count),
                    style: AppTheme.body(size: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: count == 0
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No files attached yet. Media is optional.',
                        style: AppTheme.body(size: 12),
                      ),
                    )
                  : GridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (var i = 0; i < count; i++)
                          _MediaTile(
                            key: ValueKey(state.media[i].path),
                            attachment: state.media[i],
                            onRemove: () => context
                                .read<FeedbackFormBloc>()
                                .add(FormMediaRemoved(i)),
                          ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({
    super.key,
    required this.attachment,
    required this.onRemove,
  });

  final MediaAttachment attachment;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: ((scale - 0.6) / 0.4).clamp(0.0, 1.0).toDouble(),
            child: child,
          ),
        );
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: attachment.isVideo
                ? const _VideoPlaceholder()
                : Image.file(
                    File(attachment.path),
                    fit: BoxFit.cover,
                    cacheWidth: 300,
                    errorBuilder: (context, error, stackTrace) =>
                        const _VideoPlaceholder(),
                  ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoPlaceholder extends StatelessWidget {
  const _VideoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.phoneOuter,
      alignment: Alignment.center,
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: Colors.white24,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
      ),
    );
  }
}
