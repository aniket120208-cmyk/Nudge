import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/data/models/feedback_entry.dart';
import 'package:nudge/features/feedback/bloc/feedback_form_bloc.dart';

void main() {
  group('details validation', () {
    test('accepts a valid name, email and contact number', () {
      const state = FeedbackFormState(
        name: 'Maya Patel',
        email: 'maya.patel@company.com',
        contact: '+1 (415) 890-2314',
      );

      expect(state.isDetailsValid, isTrue);
      expect(state.nameError, isNull);
      expect(state.emailError, isNull);
      expect(state.contactError, isNull);
    });

    test('rejects malformed values once errors are shown', () {
      const state = FeedbackFormState(
        name: 'M',
        email: 'not-an-email',
        contact: '12',
        showDetailsErrors: true,
      );

      expect(state.isDetailsValid, isFalse);
      expect(state.nameError, isNotNull);
      expect(state.emailError, isNotNull);
      expect(state.contactError, isNotNull);
    });

    test('hides field errors until a submit attempt', () {
      const state = FeedbackFormState();

      expect(state.isDetailsValid, isFalse);
      expect(state.nameError, isNull);
      expect(state.emailError, isNull);
      expect(state.contactError, isNull);
    });
  });

  group('description validation', () {
    test('requires at least ten characters', () {
      const tooShort = FeedbackFormState(description: 'Crashes');
      const valid = FeedbackFormState(description: 'Crashes after tapping save');

      expect(tooShort.isDescriptionValid, isFalse);
      expect(valid.isDescriptionValid, isTrue);
    });

    test('shows the error message only after continuing', () {
      const state = FeedbackFormState(
        description: 'Crashes',
        showDescriptionError: true,
      );

      expect(state.descriptionError, isNotNull);
    });
  });

  group('copyWith', () {
    test('mutates only the supplied fields', () {
      const state = FeedbackFormState(name: 'Maya', category: 'Bug');
      final updated = state.copyWith(category: 'Performance', media: const [
        MediaAttachment(path: 'Download/Nudge/shot.png', isVideo: false),
      ]);

      expect(updated.name, 'Maya');
      expect(updated.category, 'Performance');
      expect(updated.media, hasLength(1));
    });

    test('clears a consumed message', () {
      const state = FeedbackFormState(message: 'Unable to pick media');
      final updated = state.copyWith(clearMessage: true);

      expect(state.message, isNotNull);
      expect(updated.message, isNull);
    });

    test('increments the reset token without losing defaults', () {
      const state = FeedbackFormState(name: 'Maya', step: FormStep.media);
      final updated = state.copyWith(resetToken: state.resetToken + 1);

      expect(updated.resetToken, 1);
      expect(updated.step, FormStep.media);
    });
  });
}
