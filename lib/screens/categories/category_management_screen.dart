import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/category_catalog.dart';
import '../../models/category_record.dart';
import '../../providers/app_providers.dart';

class CategoryManagementScreen extends ConsumerStatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  ConsumerState<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState
    extends ConsumerState<CategoryManagementScreen> {
  Future<void> _editCategory([CategoryRecord? initial]) async {
    final result = await showDialog<_CategoryEditorValue>(
      context: context,
      builder: (context) => _CategoryEditorDialog(initial: initial),
    );
    if (result == null) {
      return;
    }

    final repository = ref.read(categoryRepositoryProvider);
    if (initial == null) {
      await repository.createCustom(
        name: result.name,
        colorKey: result.colorKey,
        iconKey: result.iconKey,
      );
    } else {
      await repository.updateCustom(
        initial.copyWith(
          name: result.name,
          colorKey: result.colorKey,
          iconKey: result.iconKey,
        ),
      );
    }
  }

  Future<void> _deleteCategory(CategoryRecord category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete category'),
        content: Text(
          'Documents in "${category.name}" will be moved to Others.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(categoryRepositoryProvider).deleteCustom(category.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Categories')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _editCategory,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Category'),
      ),
      body: categoriesAsync.when(
        data: (categories) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final category = categories[index];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                leading: CircleAvatar(
                  backgroundColor:
                      CategoryCatalog.resolveColor(category.colorKey),
                  foregroundColor: Colors.white,
                  child: Icon(CategoryCatalog.resolveIcon(category.iconKey)),
                ),
                title: Text(category.name),
                subtitle: Text(category.isSeeded ? 'Built-in category' : 'Custom'),
                trailing: category.isSeeded
                    ? const Icon(Icons.lock_outline_rounded)
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          IconButton(
                            onPressed: () => _editCategory(category),
                            icon: const Icon(Icons.edit_rounded),
                          ),
                          IconButton(
                            onPressed: () => _deleteCategory(category),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}

class _CategoryEditorValue {
  const _CategoryEditorValue({
    required this.name,
    required this.colorKey,
    required this.iconKey,
  });

  final String name;
  final String colorKey;
  final String iconKey;
}

class _CategoryEditorDialog extends StatefulWidget {
  const _CategoryEditorDialog({this.initial});

  final CategoryRecord? initial;

  @override
  State<_CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<_CategoryEditorDialog> {
  late final TextEditingController _nameController;
  late String _selectedColor;
  late String _selectedIcon;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _selectedColor = widget.initial?.colorKey ?? CategoryCatalog.availableColorKeys.first;
    _selectedIcon = widget.initial?.iconKey ?? CategoryCatalog.availableIconKeys.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Create category' : 'Edit category'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Category name'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedColor,
              decoration: const InputDecoration(labelText: 'Color'),
              items: CategoryCatalog.availableColorKeys
                  .map(
                    (key) => DropdownMenuItem<String>(
                      value: key,
                      child: Text(key),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => _selectedColor = value);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedIcon,
              decoration: const InputDecoration(labelText: 'Icon'),
              items: CategoryCatalog.availableIconKeys
                  .map(
                    (key) => DropdownMenuItem<String>(
                      value: key,
                      child: Text(key),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => _selectedIcon = value);
              },
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) {
              return;
            }
            Navigator.of(context).pop(
              _CategoryEditorValue(
                name: name,
                colorKey: _selectedColor,
                iconKey: _selectedIcon,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
