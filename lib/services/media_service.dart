import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../core/constants/app_constants.dart';
import 'app_storage_paths.dart';

class StoredDocumentMedia {
  const StoredDocumentMedia({
    required this.pagePaths,
    required this.thumbPaths,
  });

  final List<String> pagePaths;
  final List<String> thumbPaths;
}

class MediaService {
  MediaService({
    required AppStoragePaths storagePaths,
    ImagePicker? imagePicker,
  })  : _storagePaths = storagePaths,
        _imagePicker = imagePicker ?? ImagePicker();

  final AppStoragePaths _storagePaths;
  final ImagePicker _imagePicker;

  Future<List<XFile>> captureFromCamera() async {
    final file = await _imagePicker.pickImage(source: ImageSource.camera);
    if (file == null) {
      return const <XFile>[];
    }
    return <XFile>[file];
  }

  Future<List<XFile>> pickFromGallery() async {
    return _imagePicker.pickMultiImage();
  }

  Future<List<XFile>> retrieveLostData() async {
    final response = await _imagePicker.retrieveLostData();
    if (response.isEmpty) {
      return const <XFile>[];
    }
    return response.files ?? (response.file == null ? const [] : [response.file!]);
  }

  Future<String?> cropPage(BuildContext context, XFile file) async {
    final result = await ImageCropper().cropImage(
      sourcePath: file.path,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 92,
      uiSettings: <PlatformUiSettings>[
        AndroidUiSettings(
          toolbarTitle: AppConstants.appName,
          toolbarColor: const Color(0xFF1F2937),
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: const Color(0xFFE76F51),
          statusBarLight: false,
          lockAspectRatio: false,
        ),
      ],
    );
    return result?.path;
  }

  Future<StoredDocumentMedia> persistPages({
    required String documentId,
    required List<String> sourcePaths,
  }) async {
    final documentsRoot = await _storagePaths.documentsRoot();
    final tempRoot = await _storagePaths.tempRoot();
    final stagingDir = await Directory(
      p.join(tempRoot.path, 'stage_$documentId'),
    ).create(recursive: true);
    final targetDir = Directory(p.join(documentsRoot.path, documentId));

    final stagedPagePaths = <String>[];
    final stagedThumbPaths = <String>[];

    for (var index = 0; index < sourcePaths.length; index++) {
      final sourcePath = sourcePaths[index];
      final extension = _normalizedExtension(sourcePath);
      final pageName = 'page_${index + 1}$extension';
      final stagedPage = File(p.join(stagingDir.path, pageName));
      await File(sourcePath).copy(stagedPage.path);

      final thumbPath = await rebuildThumbnail(
        stagedPage.path,
        outputDirectory: stagingDir.path,
        index: index + 1,
      );

      stagedPagePaths.add(stagedPage.path);
      stagedThumbPaths.add(thumbPath);
    }

    if (targetDir.existsSync()) {
      await targetDir.delete(recursive: true);
    }
    await stagingDir.rename(targetDir.path);

    final pagePaths = List<String>.generate(
      stagedPagePaths.length,
      (index) => p.join(targetDir.path, p.basename(stagedPagePaths[index])),
    );
    final thumbPaths = List<String>.generate(
      stagedThumbPaths.length,
      (index) => p.join(targetDir.path, p.basename(stagedThumbPaths[index])),
    );

    return StoredDocumentMedia(pagePaths: pagePaths, thumbPaths: thumbPaths);
  }

  Future<void> deletePages(List<String> paths) async {
    final touchedParents = <String>{};

    for (final path in paths) {
      final file = File(path);
      touchedParents.add(p.dirname(path));
      if (file.existsSync()) {
        await file.delete();
      }
    }

    for (final parentPath in touchedParents) {
      final directory = Directory(parentPath);
      if (directory.existsSync() && directory.listSync().isEmpty) {
        await directory.delete(recursive: true);
      }
    }
  }

  Future<String> rebuildThumbnail(
    String sourcePath, {
    String? outputDirectory,
    int index = 1,
  }) async {
    final sourceBytes = await File(sourcePath).readAsBytes();
    final image = img.decodeImage(sourceBytes);
    final directory = outputDirectory ?? p.dirname(sourcePath);
    final file = File(p.join(directory, 'thumb_$index.jpg'));

    if (image == null) {
      await File(sourcePath).copy(file.path);
      return file.path;
    }

    final resized = image.width > 640
        ? img.copyResize(image, width: 640)
        : image;
    await file.writeAsBytes(img.encodeJpg(resized, quality: 82));
    return file.path;
  }

  String _normalizedExtension(String path) {
    final extension = p.extension(path).toLowerCase();
    return extension.isEmpty ? '.jpg' : extension;
  }
}

