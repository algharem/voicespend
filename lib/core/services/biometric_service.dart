import 'package:local_auth/local_auth.dart';
import 'package:injectable/injectable.dart';
import '../utils/app_logger.dart';

@injectable
class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      AppLogger.e('Error checking biometric availability', e);
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      AppLogger.e('Error getting available biometrics', e);
      return [];
    }
  }

  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      AppLogger.e('Error checking device support', e);
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        AppLogger.w('Biometric not available on this device');
        return false;
      }

      final result = await _localAuth.authenticate(
        localizedReason: 'Authenticate to access VoiceSpend',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      AppLogger.d('Biometric authentication result: $result');
      return result;
    } catch (e) {
      AppLogger.e('Biometric authentication error', e);
      return false;
    }
  }

  Future<void> cancelAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } catch (e) {
      AppLogger.e('Error canceling authentication', e);
    }
  }
}
