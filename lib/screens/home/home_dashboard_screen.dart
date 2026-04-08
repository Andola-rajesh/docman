import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/category_record.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/category_card.dart';
import '../../widgets/document_tile.dart';
import '../categories/category_view_screen.dart';
import '../documents/document_detail_screen.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final documentsAsync = ref.watch(documentsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(categoriesProvider);
        ref.invalidate(documentsProvider);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF1F4E5F), Color(0xFF2F6C7C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: documentsAsync.when(
              data: (documents) => categoriesAsync.when(
                data: (categories) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Offline. Private. Fast.',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${documents.length} documents across ${categories.length} categories',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withOpacity(0.84),
                      ),
                    ),
                  ],
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text(
                  'Unable to load categories.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text(
                'Unable to load documents.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Categories',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          categoriesAsync.when(
            data: (categories) => documentsAsync.when(
              data: (documents) {
                if (categories.isEmpty) {
                  return const AppEmptyState(
                    icon: Icons.category_rounded,
                    title: 'No categories available',
                    message: 'Seeded categories will appear automatically.',
                  );
                }
                final counts = <String, int>{};
                for (final document in documents) {
                  counts.update(
                    document.categoryId,
                    (value) => value + 1,
                    ifAbsent: () => 1,
                  );
                }
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return CategoryCard(
                      category: category,
                      count: counts[category.id] ?? 0,
                      onTap: () => _openCategory(context, category),
                    );
                  },
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Text(error.toString()),
            ),
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Text(error.toString()),
          ),
          const SizedBox(height: 24),
          Text(
            'Recent Documents',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          documentsAsync.when(
            data: (documents) => categoriesAsync.when(
              data: (categories) {
                if (documents.isEmpty) {
                  return const AppEmptyState(
                    icon: Icons.photo_library_rounded,
                    title: 'No documents yet',
                    message:
                        'Use the add document button to capture or import your first record.',
                  );
                }
                final categoryMap = {
                  for (final category in categories) category.id: category.name,
                };
                return Column(
                  children: documents
                      .take(6)
                      .map(
                        (document) => DocumentTile(
                          document: document,
                          categoryName: categoryMap[document.categoryId] ?? 'Unknown',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => DocumentDetailScreen(
                                  documentId: document.id,
                                ),
                              ),
                            );
                          },
                        ),
                      )
                      .toList(),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (error, _) => Text(error.toString()),
            ),
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Text(error.toString()),
          ),
        ],
      ),
    );
  }

  void _openCategory(BuildContext context, CategoryRecord category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryViewScreen(category: category),
      ),
    );
  }
}

