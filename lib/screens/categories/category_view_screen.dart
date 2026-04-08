import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/category_record.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/document_tile.dart';
import '../documents/document_detail_screen.dart';
import '../documents/document_form_screen.dart';

class CategoryViewScreen extends ConsumerWidget {
  const CategoryViewScreen({
    required this.category,
    super.key,
  });

  final CategoryRecord category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(documentsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        actions: <Widget>[
          IconButton(
            tooltip: 'Add document',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DocumentFormScreen(
                    initialCategoryId: category.id,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: documentsAsync.when(
        data: (documents) {
          final matching = documents
              .where((document) => document.categoryId == category.id)
              .toList();
          if (matching.isEmpty) {
            return AppEmptyState(
              icon: Icons.inbox_rounded,
              title: 'No documents here yet',
              message: 'Capture or import documents into ${category.name}.',
              action: FilledButton.tonal(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DocumentFormScreen(
                        initialCategoryId: category.id,
                      ),
                    ),
                  );
                },
                child: const Text('Add Document'),
              ),
            );
          }

          return categoriesAsync.when(
            data: (categories) {
              final categoryNames = {
                for (final value in categories) value.id: value.name,
              };
              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: matching.length,
                itemBuilder: (context, index) {
                  final document = matching[index];
                  return DocumentTile(
                    document: document,
                    categoryName: categoryNames[document.categoryId] ?? 'Unknown',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              DocumentDetailScreen(documentId: document.id),
                        ),
                      );
                    },
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text(error.toString())),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}

