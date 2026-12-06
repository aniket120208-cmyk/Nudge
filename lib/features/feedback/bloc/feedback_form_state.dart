part of 'feedback_form_bloc.dart';

const int kMaxMediaFiles = 6;
const int kMaxDescriptionLength = 500;
const List<String> kFeedbackCategories = [
  'Bug',
  'UI Issue',
  'Performance',
  'Other',
];

final RegExp _emailPattern = RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$');
final RegExp _nonDigits = RegExp(r'\D');

enum FormStep { details, description, media, done }

enum SubmitStatus { idle, submitting, success, failure }

class FeedbackFormState extends Equatable {
  const FeedbackFormState({
    this.name = '',
    this.email = '',
    this.contact = '',
    this.description = '',
    this.category = 'Bug',
    this.media = const [],
    this.step = FormStep.details,
    this.showDetailsErrors = false,
    this.showDescriptionError = false,
    this.submitStatus = SubmitStatus.idle,
    this.isPicking = false,
    this.message,
    this.resetToken = 0,
  });

  final String name;
  final String email;
  final String contact;
  final String description;
  final String category;
  final List<MediaAttachment> media;
  final FormStep step;
  final bool showDetailsErrors;
  final bool showDescriptionError;
  final SubmitStatus submitStatus;
  final bool isPicking;
  final String? message;
  final int resetToken;

  bool get isNameValid => name.trim().length >= 2;

  bool get isEmailValid => _emailPattern.hasMatch(email.trim());

  bool get isContactValid {
    final digits = contact.replaceAll(_nonDigits, '');
    return digits.length >= 7 && digits.length <= 15;
  }

  bool get isDetailsValid => isNameValid && isEmailValid && isContactValid;

  bool get isDescriptionValid => description.trim().length >= 10;

  String? get nameError =>
      showDetailsErrors && !isNameValid ? 'Enter your full name' : null;

  String? get emailError =>
      showDetailsErrors && !isEmailValid ? 'Enter a valid email address' : null;

  String? get contactError =>
      showDetailsErrors && !isContactValid ? 'Enter a valid contact number' : null;

  String? get descriptionError => showDescriptionError && !isDescriptionValid
      ? 'Please describe the issue in at least 10 characters'
      : null;

  FeedbackFormState copyWith({
    String? name,
    String? email,
    String? contact,
    String? description,
    String? category,
    List<MediaAttachment>? media,
    FormStep? step,
    bool? showDetailsErrors,
    bool? showDescriptionError,
    SubmitStatus? submitStatus,
    bool? isPicking,
    String? message,
    bool clearMessage = false,
    int? resetToken,
  }) {
    return FeedbackFormState(
      name: name ?? this.name,
      email: email ?? this.email,
      contact: contact ?? this.contact,
      description: description ?? this.description,
      category: category ?? this.category,
      media: media ?? this.media,
      step: step ?? this.step,
      showDetailsErrors: showDetailsErrors ?? this.showDetailsErrors,
      showDescriptionError: showDescriptionError ?? this.showDescriptionError,
      submitStatus: submitStatus ?? this.submitStatus,
      isPicking: isPicking ?? this.isPicking,
      message: clearMessage ? null : (message ?? this.message),
      resetToken: resetToken ?? this.resetToken,
    );
  }

  @override
  List<Object?> get props => [
        name,
        email,
        contact,
        description,
        category,
        media,
        step,
        showDetailsErrors,
        showDescriptionError,
        submitStatus,
        isPicking,
        message,
        resetToken,
      ];
}
