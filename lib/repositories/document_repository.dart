import 'package:hive_ce/hive.dart';

import '../models/category_record.dart';
import '../models/document_filter.dart';
import '../models/document_record.dart';

class DocumentRepository {
  DocumentRepository({
    required Box<DocumentRecord> documentsBox,
    required Box<CategoryRecord> categoriesBox,
  })  : _documentsBox = documentsBox,
        _categoriesBox = categoriesBox;

  final Box<DocumentRecord> _documentsBox;
  final Box<CategoryRecord> _categoriesBox;

  Stream<List<DocumentRecord>> watchAll() async* {
    yield getAll();
    await for (final _ in _documentsBox.watch()) {
      yield getAll();
    }
  }

  Stream<List<DocumentRecord>> watchByCategory(String categoryId) async* {
    yield getByCategory(categoryId);
    await for (final _ in _documentsBox.watch()) {
      yield getByCategory(categoryId);
    }
  }

  List<DocumentRecord> getAll() {
    final documents = _documentsBox.values.toList()
      ..sort((left, right) => right.documentDate.compareTo(left.documentDate));
    return documents;
  }

  List<DocumentRecord> getByCategory(String categoryId) {
    return getAll()
        .where((document) => document.categoryId == categoryId)
        .toList();
  }

  List<DocumentRecord> search(String query, DocumentFilter filters) {
    final normalizedQuery = query.trim().toLowerCase();
    final normalizedStartDate = filters.startDate == null
        ? null
        : DateTime(
            filters.startDate!.year,
            filters.startDate!.month,
            filters.startDate!.day,
          );
    final normalizedEndDate = filters.endDate == null
        ? null
        : DateTime(
            filters.endDate!.year,
            filters.endDate!.month,
            filters.endDate!.day,
            23,
            59,
            59,
            999,
          );
    final categoryById = {
      for (final category in _categoriesBox.values) category.id: category,
    };

    return getAll().where((document) {
      final category = categoryById[document.categoryId];
      final matchesQuery = normalizedQuery.isEmpty ||
          document.title.toLowerCase().contains(normalizedQuery) ||
          document.tags.any(
            (tag) => tag.toLowerCase().contains(normalizedQuery),
          ) ||
          (category?.name.toLowerCase().contains(normalizedQuery) ?? false);

      final matchesCategory =
          filters.categoryId == null || document.categoryId == filters.categoryId;
      final matchesStart = normalizedStartDate == null ||
          !document.documentDate.isBefore(normalizedStartDate);
      final matchesEnd = normalizedEndDate == null ||
          !document.documentDate.isAfter(normalizedEndDate);

      return matchesQuery && matchesCategory && matchesStart && matchesEnd;
    }).toList();
  }

  Future<void> save(DocumentRecord record) async {
    await _documentsBox.put(record.id, record);
  }

  Future<void> delete(String documentId) async {
    await _documentsBox.delete(documentId);
  }

  Future<void> replaceAll(List<DocumentRecord> documents) async {
    await _documentsBox.clear();
    for (final document in documents) {
      await _documentsBox.put(document.id, document);
    }
  }
}
