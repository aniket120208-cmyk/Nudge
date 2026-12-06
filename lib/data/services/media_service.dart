import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/errors/app_exceptions.dart';
import '../models/feedback_entry.dart';
import 'device_service.dart';

enum MediaPickSource { camera, gallery, video }

class PickResult {
  const PickResult({required this.items, required this.oversized});

  final List<MediaAttachment> items;
  final int oversized;
}

class MediaService {
  MediaService(this._deviceService);

  static const int maxFileBytes = 25 * 1024 * 1024;
  static const String saveFolder = 'Nudge';
  static const Set<String> _videoExtensions = {
    '.mp4',
    '.mov',
    '.mkv',
    '.webm',
    '.3gp',
    '.avi',
  };

  final DeviceService _deviceService;
  final ImagePicker _picker = ImagePicker();
  final MediaStore _mediaStore = MediaStore();

  Future<void> initialize() async {
    await MediaStore.ensureInitialized();
    MediaStore.appFolder = saveFolder;
  }

  Future<PickResult> pick(MediaPickSource source) async {
    final files = switch (source) {
      MediaPickSource.camera => await _single(
          _picker.pickImage(source: ImageSource.camera, imageQuality: 85),
        ),
      MediaPickSource.video => await _single(
          _picker.pickVideo(
            source: ImageSource.camera,
            maxDuration: const Duration(minutes: 2),
          ),
        ),
      MediaPickSource.gallery =>
        await _picker.pickMultipleMedia(imageQuality: 85),
    };

    final items = <MediaAttachment>[];
    var oversized = 0;
    for (final file in files) {
      final size = await File(file.path).length();
      if (size > maxFileBytes) {
        oversized++;
        continue;
      }
      items.add(MediaAttachment(path: file.path, isVideo: _isVideo(file.path)));
    }
    return PickResult(items: items, oversized: oversized);
  }

  Future<MediaAttachment> saveToDownloads(MediaAttachment attachment) async {
    await _ensureStorageAccess();
    final info = await _mediaStore.saveFile(
      tempFilePath: attachment.path,
      dirType: DirType.download,
      dirName: DirName.download,
    );
    if (info == null) {
      throw const AppException('Unable to save the attached media');
    }
    return MediaAttachment(
      path: 'Download/$saveFolder/${info.name}',
      isVideo: attachment.isVideo,
    );
  }

  Future<String> saveCsvToDownloads(String content) async {
    await _ensureStorageAccess();
    final directory = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final file = File(p.join(directory.path, 'nudge_feedback_$stamp.csv'));
    await file.writeAsString(content);
    final info = await _mediaStore.saveFile(
      tempFilePath: file.path,
      dirType: DirType.download,
      dirName: DirName.download,
    );
    if (info == null) {
      throw const AppException('Unable to save the CSV file');
    }
    return 'Download/$saveFolder/${info.name}';
  }

  Future<List<XFile>> _single(Future<XFile?> pending) async {
    final file = await pending;
    return file == null ? <XFile>[] : <XFile>[file];
  }

  bool _isVideo(String path) {
    return _videoExtensions.contains(p.extension(path).toLowerCase());
  }

  Future<void> _ensureStorageAccess() async {
    final sdk = await _deviceService.sdkInt();
    if (sdk > 29) return;
    final status = await Permission.storage.request();
    if (!status.isGranted && sdk <= 28) {
      throw const AppException('Storage permission is required to save files');
    }
  }
}
