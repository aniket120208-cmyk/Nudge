import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/feedback_form_bloc.dart';

class StepBackScope extends StatelessWidget {
  const StepBackScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          context.read<FeedbackFormBloc>().add(const FormStepBack());
        }
      },
      child: child,
    );
  }
}
