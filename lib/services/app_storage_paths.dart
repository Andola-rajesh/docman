import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class AppStoragePaths {
  Future<Directory> appRoot() async {
    final directory = await getApplicationSupportDirectory();
    return _ensureDirectory(p.join(directory.path, 'docman'));
  }

  Future<Directory> documentsRoot() async {
    final root = await appRoot();
    return _ensureDirectory(p.join(root.path, 'documents'));
  }

  Future<Directory> backupRoot() async {
    final root = await appRoot();
    return _ensureDirectory(p.join(root.path, 'backups'));
  }

  Future<Directory> tempRoot() async {
    final root = await appRoot();
    return _ensureDirectory(p.join(root.path, 'temp'));
  }

  Future<Directory> _ensureDirectory(String path) async {
    final directory = Directory(path);
    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }
    return directory;
  }
}

