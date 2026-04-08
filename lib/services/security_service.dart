import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import '../core/constants/app_constants.dart';
import '../models/security_state.dart';

class SecurityService {
  SecurityService({
    required FlutterSecureStorage secureStorage,
    required LocalAuthentication localAuthentication,
  })  : _secureStorage = secureStorage,
        _localAuthentication = localAuthentication;

  final FlutterSecureStorage _secureStorage;
  final LocalAuthentication _localAuthentication;

  Future<Uint8List> getOrCreateHiveKey() async {
    final encodedKey = await _secureStorage.read(
      key: AppConstants.secureStorageHiveKey,
    );
    if (encodedKey != null) {
      return base64Decode(encodedKey);
    }

    final random = Random.secure();
    final key = Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    await _secureStorage.write(
      key: AppConstants.secureStorageHiveKey,
      value: base64Encode(key),
    );
    return key;
  }

  Future<SecurityState> initializeLockState() async {
    final pinHash = await _secureStorage.read(
      key: AppConstants.secureStoragePinHash,
    );
    final biometricEnabled =
        (await _secureStorage.read(
          key: AppConstants.secureStorageBiometricEnabled,
        )) ==
        'true';
    final biometricAvailable = await _isBiometricAvailable();

    return SecurityState(
      initialized: true,
      pinConfigured: pinHash != null,
      biometricAvailable: biometricAvailable,
      biometricEnabled: biometricEnabled && biometricAvailable,
      locked: pinHash != null,
    );
  }

  Future<void> setPin(String pin) async {
    final hash = sha256.convert(utf8.encode(pin)).toString();
    await _secureStorage.write(
      key: AppConstants.secureStoragePinHash,
      value: hash,
    );
  }

  Future<bool> verifyPin(String pin) async {
    final savedHash = await _secureStorage.read(
      key: AppConstants.secureStoragePinHash,
    );
    if (savedHash == null) {
      return false;
    }
    final candidateHash = sha256.convert(utf8.encode(pin)).toString();
    return candidateHash == savedHash;
  }

  Future<bool> toggleBiometric(bool enabled) async {
    final canUse = await _isBiometricAvailable();
    if (enabled && !canUse) {
      return false;
    }
    await _secureStorage.write(
      key: AppConstants.secureStorageBiometricEnabled,
      value: enabled.toString(),
    );
    return true;
  }

  Future<bool> unlockWithBiometricOrPin({String? pin}) async {
    if (pin != null) {
      return verifyPin(pin);
    }

    try {
      return await _localAuthentication.authenticate(
        localizedReason: 'Unlock your encrypted document vault',
        biometricOnly: true,
        options: const AuthenticationOptions(
          stickyAuth: true,
          sensitiveTransaction: true,
          useErrorDialogs: true,
        ),
      );
    } on PlatformException {
      return false;
    }
  }

  SecurityState lockOnBackground(SecurityState current) {
    if (!current.pinConfigured) {
      return current;
    }
    return current.copyWith(locked: true, clearError: true);
  }

  Future<bool> _isBiometricAvailable() async {
    try {
      final canCheck = await _localAuthentication.canCheckBiometrics;
      final isSupported = await _localAuthentication.isDeviceSupported();
      return canCheck && isSupported;
    } on PlatformException {
      return false;
    }
  }
}

