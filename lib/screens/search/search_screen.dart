import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../models/document_filter.dart';
import '../../providers/app_providers.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/document_tile.dart';
import '../documents/document_detail_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();
  DocumentFilter _filter = const DocumentFilter();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _filter.startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() => _filter = _filter.copyWith(startDate: date));
    }
  }

  Future<void> _pickEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _filter.endDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() => _filter = _filter.copyWith(endDate: date));
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final documentsAsync = ref.watch(documentsProvider);
    final repository = ref.read(documentRepositoryProvider);

    return categoriesAsync.when(
      data: (categories) {
        final results = repository.search(_queryController.text, _filter);
        final categoryMap = {
          for (final category in categories) category.id: category.name,
        };

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: <Widget>[
            TextField(
              controller: _queryController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search by title, tag, or category',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: _filter.categoryId,
              decoration: const InputDecoration(labelText: 'Category filter'),
              items: <DropdownMenuItem<String?>>[
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All categories'),
                ),
                ...categories.map(
                  (category) => DropdownMenuItem<String?>(
                    value: category.id,
                    child: Text(category.name),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(
                  () => _filter = _filter.copyWith(
                    categoryId: value,
                    clearCategory: value == null,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilterChip(
                  selected: _filter.startDate != null,
                  label: Text(
                    _filter.startDate == null
                        ? 'From date'
                        : 'From ${formatDate(_filter.startDate!)}',
                  ),
                  onSelected: (_) => _pickStartDate(),
                  onDeleted: _filter.startDate == null
                      ? null
                      : () => setState(
                            () => _filter = _filter.copyWith(
                              clearStartDate: true,
                            ),
                          ),
                ),
                FilterChip(
                  selected: _filter.endDate != null,
                  label: Text(
                    _filter.endDate == null
                        ? 'To date'
                        : 'To ${formatDate(_filter.endDate!)}',
                  ),
                  onSelected: (_) => _pickEndDate(),
                  onDeleted: _filter.endDate == null
                      ? null
                      : () => setState(
                            () => _filter = _filter.copyWith(
                              clearEndDate: true,
                            ),
                          ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            documentsAsync.when(
              data: (_) {
                if (results.isEmpty) {
                  return const AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching documents',
                    message:
                        'Try a different title, tag, category, or date range.',
                  );
                }
                return Column(
                  children: results
                      .map(
                        (document) => DocumentTile(
                          document: document,
                          categoryName:
                              categoryMap[document.categoryId] ?? 'Unknown',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    DocumentDetailScreen(documentId: document.id),
                              ),
                            );
                          },
                        ),
                      )
                      .toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Text(error.toString()),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text(error.toString())),
    );
  }
}

