import 'package:get_it/get_it.dart';

import '../../data/services/auth_service.dart';
import '../../data/services/biometric_service.dart';
import '../../data/services/database_service.dart';
import '../../data/services/device_service.dart';
import '../../data/services/export_service.dart';
import '../../data/services/media_service.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  final database = DatabaseService();
  await database.initialize();

  final device = DeviceService();
  final media = MediaService(device);
  await media.initialize();

  sl
    ..registerSingleton<DatabaseService>(database)
    ..registerSingleton<DeviceService>(device)
    ..registerSingleton<MediaService>(media)
    ..registerLazySingleton<AuthService>(AuthService.new)
    ..registerLazySingleton<BiometricService>(BiometricService.new)
    ..registerLazySingleton<ExportService>(
      () => ExportService(sl<DatabaseService>(), sl<MediaService>()),
    );
}
