import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/step_header.dart';
import '../bloc/feedback_form_bloc.dart';
import 'widgets/step_back_scope.dart';

class BugDescriptionScreen extends StatefulWidget {
  const BugDescriptionScreen({super.key});

  @override
  State<BugDescriptionScreen> createState() => _BugDescriptionScreenState();
}

class _BugDescriptionScreenState extends State<BugDescriptionScreen> {
  late final TextEditingController _description;

  @override
  void initState() {
    super.initState();
    _description = TextEditingController(
      text: context.read<FeedbackFormBloc>().state.description,
    );
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    context.read<FeedbackFormBloc>().add(const FormDescriptionSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final bloc = context.read<FeedbackFormBloc>();

    return StepBackScope(
      child: BlocListener<FeedbackFormBloc, FeedbackFormState>(
        listenWhen: (previous, current) =>
            previous.step != current.step &&
            current.step == FormStep.media &&
            previous.step.index < current.step.index,
        listener: (context, state) =>
            Navigator.of(context).pushNamed(AppRoutes.media),
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                children: [
                  const FadeSlideIn(
                    replayOnReveal: true,
                    child: StepHeader(
                      step: 2,
                      total: 3,
                      title: 'Describe the Issue',
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeSlideIn(
                            replayOnReveal: true,
                            delay: const Duration(milliseconds: 150),
                            child: _DescriptionCard(
                              controller: _description,
                              onChanged: (value) =>
                                  bloc.add(FormDescriptionChanged(value)),
                            ),
                          ),
                          const SizedBox(height: 24),
                          FadeSlideIn(
                            replayOnReveal: true,
                            delay: const Duration(milliseconds: 250),
                            child: Text(
                              'Category (optional)',
                              style: AppTheme.body(
                                size: 13,
                                weight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const FadeSlideIn(
                            replayOnReveal: true,
                            delay: Duration(milliseconds: 320),
                            child: _CategoryChips(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeSlideIn(
                    replayOnReveal: true,
                    delay: const Duration(milliseconds: 400),
                    child: Row(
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
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrimaryButton(
                            label: 'Next',
                            trailing: const Icon(
                              Icons.arrow_forward,
                              size: 20,
                              color: Colors.white,
                            ),
                            onPressed: _next,
                          ),
                        ),
                      ],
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

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Issue details',
            style: AppTheme.body(
              size: 13,
              weight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          BlocBuilder<FeedbackFormBloc, FeedbackFormState>(
            buildWhen: (previous, current) =>
                previous.descriptionError != current.descriptionError,
            builder: (context, state) {
              return TextField(
                controller: controller,
                onChanged: onChanged,
                onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                minLines: 6,
                maxLines: 6,
                maxLength: kMaxDescriptionLength,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: AppTheme.body(size: 15, color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'What went wrong?',
                  counterText: '',
                  errorText: state.descriptionError,
                  fillColor: AppColors.background,
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Include steps to reproduce if possible',
                  style: AppTheme.body(size: 12),
                ),
              ),
              BlocBuilder<FeedbackFormBloc, FeedbackFormState>(
                buildWhen: (previous, current) =>
                    previous.description.length != current.description.length,
                builder: (context, state) {
                  return Text(
                    '${state.description.length} / $kMaxDescriptionLength',
                    style: AppTheme.body(size: 12),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedbackFormBloc, FeedbackFormState>(
      buildWhen: (previous, current) => previous.category != current.category,
      builder: (context, state) {
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final category in kFeedbackCategories)
              _CategoryChip(
                label: category,
                selected: category == state.category,
                onTap: () => context
                    .read<FeedbackFormBloc>()
                    .add(FormCategorySelected(category)),
              ),
          ],
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: selected
                  ? Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.check,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Text(
              label,
              style: AppTheme.body(
                size: 13,
                weight: FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
