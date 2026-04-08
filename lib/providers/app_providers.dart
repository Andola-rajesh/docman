import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:local_auth/local_auth.dart';
import 'package:share_plus/share_plus.dart';

import '../models/category_record.dart';
import '../models/document_record.dart';
import '../models/security_state.dart';
import '../repositories/category_repository.dart';
import '../repositories/document_repository.dart';
import '../services/app_storage_paths.dart';
import '../services/backup_service.dart';
import '../services/media_service.dart';
import '../services/security_service.dart';

final categoryBoxProvider = Provider<Box<CategoryRecord>>((ref) {
  throw UnimplementedError('Override categoryBoxProvider in main().');
});

final documentBoxProvider = Provider<Box<DocumentRecord>>((ref) {
  throw UnimplementedError('Override documentBoxProvider in main().');
});

final storagePathsProvider = Provider<AppStoragePaths>((ref) {
  return AppStoragePaths();
});

final localAuthenticationProvider = Provider<LocalAuthentication>((ref) {
  return LocalAuthentication();
});

final securityServiceProvider = Provider<SecurityService>((ref) {
  throw UnimplementedError('Override securityServiceProvider in main().');
});

final mediaServiceProvider = Provider<MediaService>((ref) {
  return MediaService(storagePaths: ref.watch(storagePathsProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(
    categoriesBox: ref.watch(categoryBoxProvider),
    documentsBox: ref.watch(documentBoxProvider),
  );
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepository(
    documentsBox: ref.watch(documentBoxProvider),
    categoriesBox: ref.watch(categoryBoxProvider),
  );
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    storagePaths: ref.watch(storagePathsProvider),
    readCategories: () => ref.read(categoryRepositoryProvider).getAll(),
    readDocuments: () => ref.read(documentRepositoryProvider).getAll(),
    replaceAllData: (categories, documents) async {
      final categoryBox = ref.read(categoryBoxProvider);
      await categoryBox.clear();
      for (final category in categories) {
        await categoryBox.put(category.id, category);
      }
      await ref.read(documentRepositoryProvider).replaceAll(documents);
    },
  );
});

final startupProvider = FutureProvider<void>((ref) async {
  await ref.read(categoryRepositoryProvider).seedDefaults();
  await ref.read(lockControllerProvider.notifier).initialize();
});

final categoriesProvider = StreamProvider<List<CategoryRecord>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchAll();
});

final documentsProvider = StreamProvider<List<DocumentRecord>>((ref) {
  return ref.watch(documentRepositoryProvider).watchAll();
});

final lockControllerProvider =
    StateNotifierProvider<LockController, SecurityState>((ref) {
      return LockController(ref.watch(securityServiceProvider));
    });

class LockController extends StateNotifier<SecurityState> {
  LockController(this._securityService) : super(SecurityState.initial());

  final SecurityService _securityService;

  Future<void> initialize() async {
    state = await _securityService.initializeLockState();
  }

  Future<bool> setPin(String pin) async {
    await _securityService.setPin(pin);
    state = state.copyWith(
      initialized: true,
      pinConfigured: true,
      locked: false,
      clearError: true,
    );
    return true;
  }

  Future<bool> unlockWithPin(String pin) async {
    final verified = await _securityService.unlockWithBiometricOrPin(pin: pin);
    state = state.copyWith(
      locked: !verified,
      errorMessage: verified ? null : 'Incorrect PIN. Try again.',
      clearError: verified,
    );
    return verified;
  }

  Future<bool> unlockWithBiometric() async {
    final unlocked = await _securityService.unlockWithBiometricOrPin();
    state = state.copyWith(
      locked: !unlocked,
      errorMessage: unlocked ? null : 'Biometric unlock failed.',
      clearError: unlocked,
    );
    return unlocked;
  }

  Future<void> toggleBiometric(bool enabled) async {
    final success = await _securityService.toggleBiometric(enabled);
    state = state.copyWith(
      biometricEnabled: success ? enabled : false,
      errorMessage: success ? null : 'Biometric unlock is unavailable.',
      clearError: success,
    );
  }

  void lock() {
    state = _securityService.lockOnBackground(state);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

Future<void> exportBackup(BuildContext context, WidgetRef ref) async {
  final file = await ref.read(backupServiceProvider).exportZip();
  await SharePlus.instance.share(
    ShareParams(
      files: <XFile>[XFile(file.path)],
      text: 'DocMan offline backup',
      subject: 'DocMan Backup',
    ),
  );
}

Future<void> importBackup(BuildContext context, WidgetRef ref) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const <String>['zip'],
  );
  final path = result?.files.single.path;
  if (path == null) {
    return;
  }
  final file = File(path);
  await ref.read(backupServiceProvider).restoreZipReplaceAll(file);
}

