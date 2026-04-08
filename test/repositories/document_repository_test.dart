import 'package:flutter_test/flutter_test.dart';

import 'package:docman/models/category_record.dart';
import 'package:docman/models/document_filter.dart';
import 'package:docman/models/document_record.dart';
import 'package:docman/repositories/document_repository.dart';

import '../test_hive.dart';

void main() {
  late TestHiveStore store;
  late DocumentRepository repository;

  setUp(() async {
    store = await openTestHiveStore();
    repository = DocumentRepository(
      documentsBox: store.documentBox,
      categoriesBox: store.categoryBox,
    );

    await store.categoryBox.put(
      'seed-warranty',
      CategoryRecord(
        id: 'seed-warranty',
        name: 'Warranty Documents',
        isSeeded: true,
        colorKey: 'emerald',
        iconKey: 'shield',
        createdAt: DateTime(2026, 4, 1),
        updatedAt: DateTime(2026, 4, 1),
      ),
    );
    await store.categoryBox.put(
      'seed-insurance',
      CategoryRecord(
        id: 'seed-insurance',
        name: 'Insurance Documents',
        isSeeded: true,
        colorKey: 'rose',
        iconKey: 'shield',
        createdAt: DateTime(2026, 4, 1),
        updatedAt: DateTime(2026, 4, 1),
      ),
    );

    await repository.save(
      DocumentRecord(
        id: 'doc-1',
        title: 'Bike insurance policy',
        categoryId: 'seed-insurance',
        documentDate: DateTime(2026, 4, 3, 16),
        notes: '',
        tags: const <String>['renewal'],
        pagePaths: const <String>['/tmp/doc-1.jpg'],
        thumbPaths: const <String>['/tmp/thumb-1.jpg'],
        createdAt: DateTime(2026, 4, 3),
        updatedAt: DateTime(2026, 4, 3),
      ),
    );
    await repository.save(
      DocumentRecord(
        id: 'doc-2',
        title: 'Fridge warranty card',
        categoryId: 'seed-warranty',
        documentDate: DateTime(2026, 4, 7, 8),
        notes: '',
        tags: const <String>['appliance'],
        pagePaths: const <String>['/tmp/doc-2.jpg'],
        thumbPaths: const <String>['/tmp/thumb-2.jpg'],
        createdAt: DateTime(2026, 4, 7),
        updatedAt: DateTime(2026, 4, 7),
      ),
    );
  });

  tearDown(() async {
    await store.dispose();
  });

  test('search matches title, tags, category, and date filters', () {
    final insuranceResults = repository.search(
      'insurance',
      const DocumentFilter(),
    );
    final applianceResults = repository.search(
      'appliance',
      const DocumentFilter(),
    );
    final filteredByDate = repository.search(
      '',
      DocumentFilter(
        startDate: DateTime(2026, 4, 7),
        endDate: DateTime(2026, 4, 7),
      ),
    );
    final filteredByCategory = repository.search(
      '',
      const DocumentFilter(categoryId: 'seed-warranty'),
    );

    expect(insuranceResults.map((item) => item.id), contains('doc-1'));
    expect(applianceResults.map((item) => item.id), contains('doc-2'));
    expect(filteredByDate.map((item) => item.id), equals(const <String>['doc-2']));
    expect(
      filteredByCategory.map((item) => item.id),
      equals(const <String>['doc-2']),
    );
  });
}
