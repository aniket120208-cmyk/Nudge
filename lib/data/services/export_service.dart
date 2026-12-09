import 'package:csv/csv.dart';

import '../../core/errors/app_exceptions.dart';
import '../models/feedback_entry.dart';
import 'database_service.dart';
import 'media_service.dart';

class ExportResult {
  const ExportResult({required this.count, required this.location});

  final int count;
  final String location;
}

class ExportService {
  ExportService(this._database, this._mediaService);

  static const List<String> _header = [
    'Device Owner',
    'User Details',
    'Bug/Issue',
    'User Device',
    'Description and Media Links',
  ];

  final DatabaseService _database;
  final MediaService _mediaService;

  Future<ExportResult> exportAll() async {
    final entries = await _database.getAllFeedback();
    if (entries.isEmpty) {
      throw const AppException('There is no feedback to export yet');
    }
    final rows = <List<String>>[_header, ...entries.map(_toRow)];
    final csv = const ListToCsvConverter().convert(rows);
    final location = await _mediaService.saveCsvToDownloads('\uFEFF$csv');
    return ExportResult(count: entries.length, location: location);
  }

  List<String> _toRow(FeedbackEntry entry) {
    final links = entry.media.map((item) => item.path).join('; ');
    final description =
        links.isEmpty ? entry.description : '${entry.description}\nMedia: $links';
    return [
      entry.ownerEmail,
      'Name: ${entry.userName} | Email: ${entry.userEmail} | Contact: ${entry.userContact}',
      entry.category,
      entry.deviceInfo,
      description,
    ];
  }
}
