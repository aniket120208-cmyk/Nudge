import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../data/services/biometric_service.dart';
import '../../../data/services/export_service.dart';

part 'export_event.dart';
part 'export_state.dart';

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc({
    required BiometricService biometricService,
    required ExportService exportService,
  })  : _biometricService = biometricService,
        _exportService = exportService,
        super(const ExportState()) {
    on<ExportRequested>(_onRequested);
    on<ExportReset>((event, emit) => emit(const ExportState()));
  }

  final BiometricService _biometricService;
  final ExportService _exportService;

  Future<void> _onRequested(
    ExportRequested event,
    Emitter<ExportState> emit,
  ) async {
    if (state.status == ExportStatus.authenticating ||
        state.status == ExportStatus.exporting) {
      return;
    }
    emit(const ExportState(status: ExportStatus.authenticating));
    try {
      final verified = await _biometricService.authenticate(
        reason: 'Verify your identity to export feedback',
        biometricOnly: event.biometricOnly,
      );
      if (!verified) {
        emit(
          const ExportState(
            status: ExportStatus.failure,
            message: 'Verification was cancelled',
          ),
        );
        return;
      }
      emit(const ExportState(status: ExportStatus.exporting));
      final result = await _exportService.exportAll();
      emit(
        ExportState(
          status: ExportStatus.success,
          count: result.count,
          location: result.location,
        ),
      );
    } on AppException catch (error) {
      emit(ExportState(status: ExportStatus.failure, message: error.message));
    } catch (_) {
      emit(
        const ExportState(
          status: ExportStatus.failure,
          message: 'Something went wrong while exporting',
        ),
      );
    }
  }
}
