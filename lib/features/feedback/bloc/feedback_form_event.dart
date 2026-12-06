part of 'feedback_form_bloc.dart';

sealed class FeedbackFormEvent extends Equatable {
  const FeedbackFormEvent();

  @override
  List<Object?> get props => [];
}

final class FormNameChanged extends FeedbackFormEvent {
  const FormNameChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class FormEmailChanged extends FeedbackFormEvent {
  const FormEmailChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class FormContactChanged extends FeedbackFormEvent {
  const FormContactChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class FormDescriptionChanged extends FeedbackFormEvent {
  const FormDescriptionChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class FormCategorySelected extends FeedbackFormEvent {
  const FormCategorySelected(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class FormDetailsSubmitted extends FeedbackFormEvent {
  const FormDetailsSubmitted();
}

final class FormDescriptionSubmitted extends FeedbackFormEvent {
  const FormDescriptionSubmitted();
}

final class FormStepBack extends FeedbackFormEvent {
  const FormStepBack();
}

final class FormMediaPickRequested extends FeedbackFormEvent {
  const FormMediaPickRequested(this.source);

  final MediaPickSource source;

  @override
  List<Object?> get props => [source];
}

final class FormMediaRemoved extends FeedbackFormEvent {
  const FormMediaRemoved(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

final class FormSubmitted extends FeedbackFormEvent {
  const FormSubmitted();
}

final class FormMessageConsumed extends FeedbackFormEvent {
  const FormMessageConsumed();
}

final class FormReset extends FeedbackFormEvent {
  const FormReset();
}
