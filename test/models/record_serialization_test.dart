import 'package:flutter_test/flutter_test.dart';

import 'package:docman/models/category_record.dart';
import 'package:docman/models/document_record.dart';

void main() {
  test('CategoryRecord JSON round-trip preserves values', () {
    final record = CategoryRecord(
      id: 'category-1',
      name: 'Insurance',
      isSeeded: false,
      colorKey: 'teal',
      iconKey: 'shield',
      createdAt: DateTime(2026, 4, 8),
      updatedAt: DateTime(2026, 4, 9),
    );

    final restored = CategoryRecord.fromJson(record.toJson());

    expect(restored.id, record.id);
    expect(restored.name, record.name);
    expect(restored.isSeeded, record.isSeeded);
    expect(restored.colorKey, record.colorKey);
    expect(restored.iconKey, record.iconKey);
    expect(restored.createdAt, record.createdAt);
    expect(restored.updatedAt, record.updatedAt);
  });

  test('DocumentRecord JSON round-trip preserves values', () {
    final record = DocumentRecord(
      id: 'document-1',
      title: 'Laptop Invoice',
      categoryId: 'seed-electronics',
      documentDate: DateTime(2026, 4, 1),
      notes: 'Stored in drawer',
      tags: const <String>['invoice', 'electronics'],
      pagePaths: const <String>['/tmp/page_1.jpg'],
      thumbPaths: const <String>['/tmp/thumb_1.jpg'],
      createdAt: DateTime(2026, 4, 1, 10),
      updatedAt: DateTime(2026, 4, 2, 10),
    );

    final restored = DocumentRecord.fromJson(record.toJson());

    expect(restored.id, record.id);
    expect(restored.title, record.title);
    expect(restored.categoryId, record.categoryId);
    expect(restored.documentDate, record.documentDate);
    expect(restored.notes, record.notes);
    expect(restored.tags, record.tags);
    expect(restored.pagePaths, record.pagePaths);
    expect(restored.thumbPaths, record.thumbPaths);
    expect(restored.createdAt, record.createdAt);
    expect(restored.updatedAt, record.updatedAt);
  });
}

