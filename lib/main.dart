import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'models/category_record.dart';
import 'models/document_record.dart';
import 'providers/app_providers.dart';
import 'services/security_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(CategoryRecordAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(DocumentRecordAdapter());
  }

  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final localAuthentication = LocalAuthentication();
  final securityService = SecurityService(
    secureStorage: secureStorage,
    localAuthentication: localAuthentication,
  );
  final encryptionKey = await securityService.getOrCreateHiveKey();

  final categoryBox = await _openEncryptedBox<CategoryRecord>(
    AppConstants.categoriesBox,
    encryptionKey,
  );
  final documentBox = await _openEncryptedBox<DocumentRecord>(
    AppConstants.documentsBox,
    encryptionKey,
  );

  runApp(
    ProviderScope(
      overrides: <Override>[
        categoryBoxProvider.overrideWithValue(categoryBox),
        documentBoxProvider.overrideWithValue(documentBox),
        securityServiceProvider.overrideWithValue(securityService),
      ],
      child: const DocManApp(),
    ),
  );
}

Future<Box<T>> _openEncryptedBox<T>(String name, Uint8List key) {
  return Hive.openBox<T>(
    name,
    encryptionCipher: HiveAesCipher(key),
  );
}
