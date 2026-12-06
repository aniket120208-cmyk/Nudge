import 'package:device_info_plus/device_info_plus.dart';

class DeviceService {
  final DeviceInfoPlugin _plugin = DeviceInfoPlugin();
  String? _description;
  int? _sdkInt;

  Future<String> describe() async {
    final cached = _description;
    if (cached != null) return cached;
    final info = await _plugin.androidInfo;
    final value =
        '${info.manufacturer} ${info.model} (Android ${info.version.release}, API ${info.version.sdkInt})';
    _description = value;
    return value;
  }

  Future<int> sdkInt() async {
    final cached = _sdkInt;
    if (cached != null) return cached;
    final info = await _plugin.androidInfo;
    _sdkInt = info.version.sdkInt;
    return info.version.sdkInt;
  }
}
