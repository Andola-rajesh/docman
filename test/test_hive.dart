import 'dart:io';

import 'package:hive_ce/hive.dart';

import 'package:docman/core/constants/app_constants.dart';
import 'package:docman/models/category_record.dart';
import 'package:docman/models/document_record.dart';

class TestHiveStore {
  TestHiveStore({
    required this.directory,
    required this.categoryBox,
    required this.documentBox,
  });

  final Directory directory;
  final Box<CategoryRecord> categoryBox;
  final Box<DocumentRecord> documentBox;

  Future<void> dispose() async {
    await categoryBox.close();
    await documentBox.close();
    await Hive.close();
    if (directory.existsSync()) {
      await directory.delete(recursive: true);
    }
  }
}

Future<TestHiveStore> openTestHiveStore() async {
  final directory = await Directory.systemTemp.createTemp('docman_test_');
  Hive.init(directory.path);
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(CategoryRecordAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(DocumentRecordAdapter());
  }

  final categoryBox = await Hive.openBox<CategoryRecord>(
    AppConstants.categoriesBox,
  );
  final documentBox = await Hive.openBox<DocumentRecord>(
    AppConstants.documentsBox,
  );

  return TestHiveStore(
    directory: directory,
    categoryBox: categoryBox,
    documentBox: documentBox,
  );
}

