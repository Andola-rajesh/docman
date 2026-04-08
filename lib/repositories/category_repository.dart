import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/category_catalog.dart';
import '../models/category_record.dart';
import '../models/document_record.dart';

class CategoryRepository {
  CategoryRepository({
    required Box<CategoryRecord> categoriesBox,
    required Box<DocumentRecord> documentsBox,
    Uuid? uuid,
  })  : _categoriesBox = categoriesBox,
        _documentsBox = documentsBox,
        _uuid = uuid ?? const Uuid();

  final Box<CategoryRecord> _categoriesBox;
  final Box<DocumentRecord> _documentsBox;
  final Uuid _uuid;

  Stream<List<CategoryRecord>> watchAll() async* {
    yield getAll();
    await for (final _ in _categoriesBox.watch()) {
      yield getAll();
    }
  }

  List<CategoryRecord> getAll() {
    final categories = _categoriesBox.values.toList()
      ..sort((left, right) {
        if (left.isSeeded != right.isSeeded) {
          return left.isSeeded ? -1 : 1;
        }
        return left.name.toLowerCase().compareTo(right.name.toLowerCase());
      });
    return categories;
  }

  Future<void> seedDefaults() async {
    final now = DateTime.now();
    for (final seed in CategoryCatalog.seededCategories) {
      if (_categoriesBox.containsKey(seed.id)) {
        continue;
      }
      await _categoriesBox.put(seed.id, CategoryCatalog.buildSeed(seed, now));
    }
  }

  Future<CategoryRecord> createCustom({
    required String name,
    required String colorKey,
    required String iconKey,
  }) async {
    final now = DateTime.now();
    final category = CategoryRecord(
      id: _uuid.v4(),
      name: name.trim(),
      isSeeded: false,
      colorKey: colorKey,
      iconKey: iconKey,
      createdAt: now,
      updatedAt: now,
    );
    await _categoriesBox.put(category.id, category);
    return category;
  }

  Future<void> updateCustom(CategoryRecord category) async {
    if (category.isSeeded) {
      throw StateError('Seeded categories cannot be edited in v1.');
    }
    await _categoriesBox.put(
      category.id,
      category.copyWith(updatedAt: DateTime.now()),
    );
  }

  Future<void> deleteCustom(String categoryId) async {
    final category = _categoriesBox.get(categoryId);
    if (category == null) {
      return;
    }
    if (category.isSeeded) {
      throw StateError('Seeded categories cannot be deleted.');
    }

    final impactedDocuments = _documentsBox.values
        .where((document) => document.categoryId == categoryId)
        .toList();

    for (final document in impactedDocuments) {
      await _documentsBox.put(
        document.id,
        document.copyWith(
          categoryId: AppConstants.othersCategoryId,
          updatedAt: DateTime.now(),
        ),
      );
    }
    await _categoriesBox.delete(categoryId);
  }
}

