part of 'export_bloc.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

final class ExportRequested extends ExportEvent {
  const ExportRequested({required this.method});

  final AuthenticationMethod method;

  @override
  List<Object?> get props => [method];
}

final class ExportReset extends ExportEvent {
  const ExportReset();
}
