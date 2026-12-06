part of 'export_bloc.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

final class ExportRequested extends ExportEvent {
  const ExportRequested({required this.biometricOnly});

  final bool biometricOnly;

  @override
  List<Object?> get props => [biometricOnly];
}

final class ExportReset extends ExportEvent {
  const ExportReset();
}
