import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/errors/app_exceptions.dart';

enum AuthenticationMethod { biometric, deviceCredential }

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> authenticate({
    required String reason,
    required AuthenticationMethod method,
  }) async {
    final supported = await _auth.isDeviceSupported();
    if (!supported) {
      throw const AppException(
        'Set up a fingerprint or screen lock on this device to continue',
      );
    }
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          biometricOnly: method == AuthenticationMethod.biometric,
          stickyAuth: true,
        ),
      );
    } on PlatformException catch (error) {
      throw AppException(_messageFor(error.code));
    }
  }

  String _messageFor(String code) {
    return switch (code) {
      'NotEnrolled' =>
        'No fingerprint is enrolled. Add one in device settings first.',
      'NotAvailable' =>
        'Biometric authentication is not available right now.',
      'PasscodeNotSet' => 'Set a screen lock on this device to continue.',
      'LockedOut' => 'Too many attempts. Please try again in a moment.',
      'PermanentlyLockedOut' =>
        'Biometrics are locked. Unlock the device with your password first.',
      _ => 'Authentication failed. Please try again.',
    };
  }
}
