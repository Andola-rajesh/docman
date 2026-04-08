import 'package:flutter_test/flutter_test.dart';

import 'package:docman/core/constants/app_constants.dart';
import 'package:docman/models/document_record.dart';
import 'package:docman/repositories/category_repository.dart';

import '../test_hive.dart';

void main() {
  late TestHiveStore store;
  late CategoryRepository repository;

  setUp(() async {
    store = await openTestHiveStore();
    repository = CategoryRepository(
      categoriesBox: store.categoryBox,
      documentsBox: store.documentBox,
    );
    await repository.seedDefaults();
  });

  tearDown(() async {
    await store.dispose();
  });

  test('deleteCustom reassigns affected documents to Others', () async {
    final custom = await repository.createCustom(
      name: 'Appliances',
      colorKey: 'orange',
      iconKey: 'description',
    );
    final document = DocumentRecord(
      id: 'doc-1',
      title: 'Mixer warranty',
      categoryId: custom.id,
      documentDate: DateTime(2026, 4, 8),
      notes: '',
      tags: const <String>['warranty'],
      pagePaths: const <String>['/tmp/page.jpg'],
      thumbPaths: const <String>['/tmp/thumb.jpg'],
      createdAt: DateTime(2026, 4, 8),
      updatedAt: DateTime(2026, 4, 8),
    );
    await store.documentBox.put(document.id, document);

    await repository.deleteCustom(custom.id);

    final updated = store.documentBox.get(document.id);
    expect(updated?.categoryId, AppConstants.othersCategoryId);
    expect(store.categoryBox.get(custom.id), isNull);
  });
}
