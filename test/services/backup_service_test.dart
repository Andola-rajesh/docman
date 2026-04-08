import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:docman/models/category_record.dart';
import 'package:docman/models/document_record.dart';
import 'package:docman/services/app_storage_paths.dart';
import 'package:docman/services/backup_service.dart';

void main() {
  test('backup export validates and restore returns absolute media paths', () async {
    final root = await Directory.systemTemp.createTemp('docman_backup_test_');
    final storagePaths = _TestStoragePaths(root);
    final documentsDir = await storagePaths.documentsRoot();
    final documentFolder = await Directory(
      p.join(documentsDir.path, 'doc-1'),
    ).create(recursive: true);
    final pageFile = File(p.join(documentFolder.path, 'page_1.jpg'));
    final thumbFile = File(p.join(documentFolder.path, 'thumb_1.jpg'));
    await pageFile.writeAsBytes(const <int>[1, 2, 3]);
    await thumbFile.writeAsBytes(const <int>[4, 5, 6]);

    final categories = <CategoryRecord>[
      CategoryRecord(
        id: 'seed-warranty',
        name: 'Warranty Documents',
        isSeeded: true,
        colorKey: 'emerald',
        iconKey: 'shield',
        createdAt: DateTime(2026, 4, 1),
        updatedAt: DateTime(2026, 4, 1),
      ),
    ];
    final documents = <DocumentRecord>[
      DocumentRecord(
        id: 'doc-1',
        title: 'Fridge warranty',
        categoryId: 'seed-warranty',
        documentDate: DateTime(2026, 4, 8),
        notes: '',
        tags: const <String>['warranty'],
        pagePaths: <String>[pageFile.path],
        thumbPaths: <String>[thumbFile.path],
        createdAt: DateTime(2026, 4, 8),
        updatedAt: DateTime(2026, 4, 8),
      ),
    ];

    List<CategoryRecord>? restoredCategories;
    List<DocumentRecord>? restoredDocuments;
    final service = BackupService(
      storagePaths: storagePaths,
      readCategories: () => categories,
      readDocuments: () => documents,
      replaceAllData: (newCategories, newDocuments) async {
        restoredCategories = newCategories;
        restoredDocuments = newDocuments;
      },
    );

    final backupFile = await service.exportZip();
    final validation = await service.validateBackup(backupFile);
    await service.restoreZipReplaceAll(backupFile);

    expect(validation.isValid, isTrue);
    expect(restoredCategories, isNotNull);
    expect(restoredDocuments, isNotNull);
    expect(restoredCategories!.single.name, 'Warranty Documents');
    expect(File(restoredDocuments!.single.pagePaths.single).existsSync(), isTrue);
    expect(File(restoredDocuments!.single.thumbPaths.single).existsSync(), isTrue);

    if (root.existsSync()) {
      await root.delete(recursive: true);
    }
  });
}

class _TestStoragePaths extends AppStoragePaths {
  _TestStoragePaths(this.root);

  final Directory root;

  @override
  Future<Directory> appRoot() async {
    if (!root.existsSync()) {
      await root.create(recursive: true);
    }
    return root;
  }
}

