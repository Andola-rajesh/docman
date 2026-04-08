import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../core/constants/app_constants.dart';
import '../models/backup_manifest.dart';
import '../models/category_record.dart';
import '../models/document_record.dart';
import 'app_storage_paths.dart';

class BackupValidationResult {
  const BackupValidationResult({
    required this.isValid,
    required this.message,
  });

  final bool isValid;
  final String message;
}

class BackupService {
  BackupService({
    required AppStoragePaths storagePaths,
    required List<CategoryRecord> Function() readCategories,
    required List<DocumentRecord> Function() readDocuments,
    required Future<void> Function(List<CategoryRecord>, List<DocumentRecord>)
        replaceAllData,
  })  : _storagePaths = storagePaths,
        _readCategories = readCategories,
        _readDocuments = readDocuments,
        _replaceAllData = replaceAllData;

  final AppStoragePaths _storagePaths;
  final List<CategoryRecord> Function() _readCategories;
  final List<DocumentRecord> Function() _readDocuments;
  final Future<void> Function(List<CategoryRecord>, List<DocumentRecord>)
      _replaceAllData;

  Future<File> exportZip() async {
    final categories = _readCategories();
    final documents = _readDocuments();
    final archive = Archive();

    final manifest = BackupManifest(
      schemaVersion: AppConstants.backupSchemaVersion,
      exportedAt: DateTime.now(),
      appVersion: AppConstants.appVersion,
      documentCount: documents.length,
      categoryCount: categories.length,
    );

    archive.addFile(
      ArchiveFile(
        'manifest.json',
        utf8.encode(jsonEncode(manifest.toJson())).length,
        utf8.encode(jsonEncode(manifest.toJson())),
      ),
    );
    archive.addFile(
      ArchiveFile(
        'categories.json',
        utf8
            .encode(
              jsonEncode(
                categories.map((category) => category.toJson()).toList(),
              ),
            )
            .length,
        utf8.encode(
          jsonEncode(categories.map((category) => category.toJson()).toList()),
        ),
      ),
    );
    archive.addFile(
      ArchiveFile(
        'documents.json',
        utf8
            .encode(
              jsonEncode(
                documents.map(_backupJsonForDocument).toList(),
              ),
            )
            .length,
        utf8.encode(
          jsonEncode(
            documents.map(_backupJsonForDocument).toList(),
          ),
        ),
      ),
    );

    for (final document in documents) {
      for (final pagePath in document.pagePaths) {
        final file = File(pagePath);
        if (!file.existsSync()) {
          continue;
        }
        archive.addFile(
          ArchiveFile(
            _relativeAssetPath(pagePath),
            await file.length(),
            await file.readAsBytes(),
          ),
        );
      }
      for (final thumbPath in document.thumbPaths) {
        final file = File(thumbPath);
        if (!file.existsSync()) {
          continue;
        }
        archive.addFile(
          ArchiveFile(
            _relativeAssetPath(thumbPath),
            await file.length(),
            await file.readAsBytes(),
          ),
        );
      }
    }

    final backupRoot = await _storagePaths.backupRoot();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final output = File(p.join(backupRoot.path, 'docman_backup_$timestamp.zip'));
    final encoded = ZipEncoder().encode(archive);
    await output.writeAsBytes(encoded ?? const <int>[]);
    return output;
  }

  Future<BackupValidationResult> validateBackup(File zipFile) async {
    try {
      final archive = ZipDecoder().decodeBytes(await zipFile.readAsBytes());
      final manifestFile = _findArchiveFile(archive, 'manifest.json');
      final categoriesFile = _findArchiveFile(archive, 'categories.json');
      final documentsFile = _findArchiveFile(archive, 'documents.json');
      if (manifestFile == null || categoriesFile == null || documentsFile == null) {
        return const BackupValidationResult(
          isValid: false,
          message: 'Backup is missing one or more required manifest files.',
        );
      }

      final manifestJson = jsonDecode(
        utf8.decode(manifestFile.readBytes() ?? const <int>[]),
      ) as Map;
      final manifest = BackupManifest.fromJson(
        Map<String, dynamic>.from(manifestJson),
      );
      if (manifest.schemaVersion != AppConstants.backupSchemaVersion) {
        return BackupValidationResult(
          isValid: false,
          message:
              'Unsupported backup schema ${manifest.schemaVersion}. Expected ${AppConstants.backupSchemaVersion}.',
        );
      }

      final documentsJson = jsonDecode(
        utf8.decode(documentsFile.readBytes() ?? const <int>[]),
      ) as List<dynamic>;
      for (final item in documentsJson) {
        final json = Map<String, dynamic>.from(item as Map);
        final pagePaths = List<String>.from(json['pagePaths'] as List<dynamic>);
        final thumbPaths = List<String>.from(json['thumbPaths'] as List<dynamic>);
        for (final assetPath in <String>[...pagePaths, ...thumbPaths]) {
          if (_findArchiveFile(archive, assetPath) == null) {
            return BackupValidationResult(
              isValid: false,
              message: 'Backup is missing asset $assetPath.',
            );
          }
        }
      }

      return const BackupValidationResult(
        isValid: true,
        message: 'Backup is valid.',
      );
    } catch (_) {
      return const BackupValidationResult(
        isValid: false,
        message: 'Backup could not be read.',
      );
    }
  }

  Future<void> restoreZipReplaceAll(File zipFile) async {
    final validation = await validateBackup(zipFile);
    if (!validation.isValid) {
      throw StateError(validation.message);
    }

    final archive = ZipDecoder().decodeBytes(await zipFile.readAsBytes());
    final appRoot = await _storagePaths.appRoot();
    final restoreRoot = Directory(p.join(appRoot.path, 'restore_stage'));
    if (restoreRoot.existsSync()) {
      await restoreRoot.delete(recursive: true);
    }
    await restoreRoot.create(recursive: true);

    for (final file in archive) {
      final outputPath = p.join(restoreRoot.path, file.name);
      if (file.isFile) {
        final outputFile = File(outputPath);
        await outputFile.parent.create(recursive: true);
        await outputFile.writeAsBytes(file.readBytes() ?? const <int>[]);
      } else {
        await Directory(outputPath).create(recursive: true);
      }
    }

    final categories = (jsonDecode(
      await File(p.join(restoreRoot.path, 'categories.json')).readAsString(),
    ) as List<dynamic>)
        .map((item) => CategoryRecord.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();

    final documents = (jsonDecode(
      await File(p.join(restoreRoot.path, 'documents.json')).readAsString(),
    ) as List<dynamic>)
        .map(
          (item) => _restoreDocumentFromBackupJson(
            Map<String, dynamic>.from(item as Map),
            appRoot.path,
          ),
        )
        .toList();

    final stagedDocumentsDir = Directory(p.join(restoreRoot.path, 'documents'));
    final targetDocumentsDir = await _storagePaths.documentsRoot();
    if (targetDocumentsDir.existsSync()) {
      await targetDocumentsDir.delete(recursive: true);
    }
    if (stagedDocumentsDir.existsSync()) {
      await stagedDocumentsDir.rename(targetDocumentsDir.path);
    }

    await _replaceAllData(categories, documents);
    if (restoreRoot.existsSync()) {
      await restoreRoot.delete(recursive: true);
    }
  }

  Map<String, dynamic> _backupJsonForDocument(DocumentRecord document) {
    return <String, dynamic>{
      ...document.toJson(),
      'pagePaths': document.pagePaths.map(_relativeAssetPath).toList(),
      'thumbPaths': document.thumbPaths.map(_relativeAssetPath).toList(),
    };
  }

  DocumentRecord _restoreDocumentFromBackupJson(
    Map<String, dynamic> json,
    String appRootPath,
  ) {
    final document = DocumentRecord.fromJson(json);
    return document.copyWith(
      pagePaths: document.pagePaths
          .map((path) => p.join(appRootPath, path))
          .toList(),
      thumbPaths: document.thumbPaths
          .map((path) => p.join(appRootPath, path))
          .toList(),
    );
  }

  String _relativeAssetPath(String absolutePath) {
    final segments = p.split(absolutePath);
    final documentsIndex = segments.lastIndexOf('documents');
    if (documentsIndex == -1) {
      return p.join('documents', p.basename(absolutePath));
    }
    return p.joinAll(segments.skip(documentsIndex));
  }

  ArchiveFile? _findArchiveFile(Archive archive, String name) {
    for (final file in archive) {
      if (file.name == name) {
        return file;
      }
    }
    return null;
  }
}
