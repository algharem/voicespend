import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

@injectable
class EncryptionService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<String?> getKey(String keyId) async {
    return await _secureStorage.read(key: 'enc_key_$keyId');
  }

  Future<void> setKey(String keyId, String key) async {
    await _secureStorage.write(key: 'enc_key_$keyId', value: key);
  }

  String hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  bool verifyPin(String pin, String hashedPin) {
    return hashPin(pin) == hashedPin;
  }

  Future<bool> hasPin() async {
    final pin = await _secureStorage.read(key: 'app_pin');
    return pin != null;
  }

  Future<void> setPin(String pin) async {
    final hashed = hashPin(pin);
    await _secureStorage.write(key: 'app_pin', value: hashed);
  }

  Future<bool> verifyStoredPin(String pin) async {
    final stored = await _secureStorage.read(key: 'app_pin');
    if (stored == null) return true;
    return verifyPin(pin, stored);
  }

  Future<void> clearPin() async {
    await _secureStorage.delete(key: 'app_pin');
  }
}
