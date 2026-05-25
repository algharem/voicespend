import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../services/biometric_service.dart';

final biometricServiceProvider = Provider((ref) => BiometricService());

final biometricAvailableProvider = FutureProvider((ref) async {
  final service = ref.watch(biometricServiceProvider);
  return await service.isBiometricAvailable();
});

final availableBiometricsProvider = FutureProvider((ref) async {
  final service = ref.watch(biometricServiceProvider);
  return await service.getAvailableBiometrics();
});

final deviceSupportsBiometricsProvider = FutureProvider((ref) async {
  final service = ref.watch(biometricServiceProvider);
  return await service.isDeviceSupported();
});

final biometricAuthenticationProvider =
    FutureProvider.family<bool, void>((ref, _) async {
  final service = ref.watch(biometricServiceProvider);
  return await service.authenticate();
});
