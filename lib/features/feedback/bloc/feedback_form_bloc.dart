import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../data/models/feedback_entry.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/database_service.dart';
import '../../../data/services/device_service.dart';
import '../../../data/services/media_service.dart';

part 'feedback_form_event.dart';
part 'feedback_form_state.dart';

class FeedbackFormBloc extends Bloc<FeedbackFormEvent, FeedbackFormState> {
  FeedbackFormBloc({
    required DatabaseService database,
    required MediaService mediaService,
    required DeviceService deviceService,
    required AuthService authService,
  })  : _database = database,
        _mediaService = mediaService,
        _deviceService = deviceService,
        _authService = authService,
        super(const FeedbackFormState()) {
    on<FormNameChanged>((event, emit) => emit(state.copyWith(name: event.value)));
    on<FormEmailChanged>(
      (event, emit) => emit(state.copyWith(email: event.value)),
    );
    on<FormContactChanged>(
      (event, emit) => emit(state.copyWith(contact: event.value)),
    );
    on<FormDescriptionChanged>(
      (event, emit) => emit(state.copyWith(description: event.value)),
    );
    on<FormCategorySelected>(
      (event, emit) => emit(state.copyWith(category: event.value)),
    );
    on<FormDetailsSubmitted>(_onDetailsSubmitted);
    on<FormDescriptionSubmitted>(_onDescriptionSubmitted);
    on<FormStepBack>(_onStepBack);
    on<FormMediaPickRequested>(_onMediaPickRequested);
    on<FormMediaRemoved>(_onMediaRemoved);
    on<FormSubmitted>(_onSubmitted);
    on<FormMessageConsumed>(
      (event, emit) => emit(state.copyWith(clearMessage: true)),
    );
    on<FormReset>(
      (event, emit) => emit(FeedbackFormState(resetToken: state.resetToken + 1)),
    );
  }

  final DatabaseService _database;
  final MediaService _mediaService;
  final DeviceService _deviceService;
  final AuthService _authService;

  void _onDetailsSubmitted(
    FormDetailsSubmitted event,
    Emitter<FeedbackFormState> emit,
  ) {
    if (!state.isDetailsValid) {
      emit(state.copyWith(showDetailsErrors: true));
      return;
    }
    emit(state.copyWith(showDetailsErrors: false, step: FormStep.description));
  }

  void _onDescriptionSubmitted(
    FormDescriptionSubmitted event,
    Emitter<FeedbackFormState> emit,
  ) {
    if (!state.isDescriptionValid) {
      emit(state.copyWith(showDescriptionError: true));
      return;
    }
    emit(state.copyWith(showDescriptionError: false, step: FormStep.media));
  }

  void _onStepBack(FormStepBack event, Emitter<FeedbackFormState> emit) {
    final previous = switch (state.step) {
      FormStep.media => FormStep.description,
      FormStep.description => FormStep.details,
      _ => state.step,
    };
    if (previous != state.step) emit(state.copyWith(step: previous));
  }

  Future<void> _onMediaPickRequested(
    FormMediaPickRequested event,
    Emitter<FeedbackFormState> emit,
  ) async {
    if (state.isPicking) return;
    if (state.media.length >= kMaxMediaFiles) {
      emit(state.copyWith(message: 'You can attach up to $kMaxMediaFiles files'));
      return;
    }
    emit(state.copyWith(isPicking: true));
    try {
      final result = await _mediaService.pick(event.source);
      final room = kMaxMediaFiles - state.media.length;
      final accepted = result.items.take(room).toList();
      final skipped = result.oversized + (result.items.length - accepted.length);
      emit(
        state.copyWith(
          media: [...state.media, ...accepted],
          isPicking: false,
          message: skipped > 0
              ? '$skipped file(s) skipped. Max 25 MB each and $kMaxMediaFiles files in total.'
              : null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isPicking: false,
          message: 'Unable to access media. Please try again.',
        ),
      );
    }
  }

  void _onMediaRemoved(
    FormMediaRemoved event,
    Emitter<FeedbackFormState> emit,
  ) {
    if (event.index < 0 || event.index >= state.media.length) return;
    final updated = [...state.media]..removeAt(event.index);
    emit(state.copyWith(media: updated));
  }

  Future<void> _onSubmitted(
    FormSubmitted event,
    Emitter<FeedbackFormState> emit,
  ) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting));
    try {
      final saved = <MediaAttachment>[];
      for (final item in state.media) {
        saved.add(await _mediaService.saveToDownloads(item));
      }
      final entry = FeedbackEntry(
        ownerEmail: _authService.currentUser?.email ?? '',
        userName: state.name.trim(),
        userEmail: state.email.trim(),
        userContact: state.contact.trim(),
        category: state.category,
        description: state.description.trim(),
        deviceInfo: await _deviceService.describe(),
        createdAt: DateTime.now(),
        media: saved,
      );
      await _database.insertFeedback(entry);
      emit(
        state.copyWith(submitStatus: SubmitStatus.success, step: FormStep.done),
      );
    } on AppException catch (error) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          message: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          message: 'Could not submit your feedback. Please try again.',
        ),
      );
    }
  }
}
