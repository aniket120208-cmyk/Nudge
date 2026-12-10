import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/step_header.dart';
import '../../auth/presentation/widgets/owner_avatar.dart';
import '../../export/presentation/export_sheet.dart';
import '../bloc/feedback_form_bloc.dart';
import 'widgets/circle_icon_button.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _contact;

  @override
  void initState() {
    super.initState();
    final state = context.read<FeedbackFormBloc>().state;
    _name = TextEditingController(text: state.name);
    _email = TextEditingController(text: state.email);
    _contact = TextEditingController(text: state.contact);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<FeedbackFormBloc>().add(const FormDetailsSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final bloc = context.read<FeedbackFormBloc>();

    return MultiBlocListener(
      listeners: [
        BlocListener<FeedbackFormBloc, FeedbackFormState>(
          listenWhen: (previous, current) =>
              previous.step != current.step &&
              current.step == FormStep.description &&
              previous.step.index < current.step.index,
          listener: (context, state) =>
              Navigator.of(context).pushNamed(AppRoutes.description),
        ),
        BlocListener<FeedbackFormBloc, FeedbackFormState>(
          listenWhen: (previous, current) =>
              previous.resetToken != current.resetToken,
          listener: (context, state) {
            _name.clear();
            _email.clear();
            _contact.clear();
          },
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              children: [
                FadeSlideIn(
                  replayOnReveal: true,
                  child: StepHeader(
                    step: 1,
                    total: 3,
                    title: 'Your Details',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleIconButton(
                          icon: Icons.file_download_outlined,
                          tooltip: 'Export feedback',
                          onTap: () => showExportSheet(context),
                        ),
                        const SizedBox(width: 10),
                        const OwnerAvatar(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: FadeSlideIn(
                      replayOnReveal: true,
                      delay: const Duration(milliseconds: 150),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: BlocBuilder<FeedbackFormBloc, FeedbackFormState>(
                          buildWhen: (previous, current) =>
                              previous.nameError != current.nameError ||
                              previous.emailError != current.emailError ||
                              previous.contactError != current.contactError,
                          builder: (context, state) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Share your contact info so our team can follow up if needed.',
                                  style: AppTheme.body(size: 13),
                                ),
                                const SizedBox(height: 20),
                                LabeledField(
                                  label: 'Full Name',
                                  hint: 'Maya Patel',
                                  icon: Icons.person_outline,
                                  controller: _name,
                                  errorText: state.nameError,
                                  keyboardType: TextInputType.name,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (value) =>
                                      bloc.add(FormNameChanged(value)),
                                ),
                                const SizedBox(height: 18),
                                LabeledField(
                                  label: 'Email',
                                  hint: 'maya.patel@company.com',
                                  icon: Icons.mail_outline,
                                  controller: _email,
                                  errorText: state.emailError,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (value) =>
                                      bloc.add(FormEmailChanged(value)),
                                ),
                                const SizedBox(height: 18),
                                LabeledField(
                                  label: 'Contact Number',
                                  hint: '+1 (415) 890-2314',
                                  icon: Icons.phone_outlined,
                                  controller: _contact,
                                  errorText: state.contactError,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.done,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9+\-\s()]'),
                                    ),
                                  ],
                                  onChanged: (value) =>
                                      bloc.add(FormContactChanged(value)),
                                  onSubmitted: (_) => _submit(),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  replayOnReveal: true,
                  delay: const Duration(milliseconds: 300),
                  child: PrimaryButton(
                    label: 'Next',
                    trailing: const Icon(
                      Icons.arrow_forward,
                      size: 20,
                      color: Colors.white,
                    ),
                    onPressed: _submit,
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
