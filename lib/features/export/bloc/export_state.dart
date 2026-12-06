part of 'export_bloc.dart';

enum ExportStatus { idle, authenticating, exporting, success, failure }

class ExportState extends Equatable {
  const ExportState({
    this.status = ExportStatus.idle,
    this.message,
    this.location,
    this.count = 0,
  });

  final ExportStatus status;
  final String? message;
  final String? location;
  final int count;

  @override
  List<Object?> get props => [status, message, location, count];
}
