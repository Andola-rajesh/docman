import 'dart:math' as math;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/formatters.dart';
import '../../models/document_record.dart';
import '../../providers/app_providers.dart';
import '../../widgets/tag_editor.dart';

class DocumentFormScreen extends ConsumerStatefulWidget {
  const DocumentFormScreen({
    this.initialDocument,
    this.initialCategoryId,
    super.key,
  });

  final DocumentRecord? initialDocument;
  final String? initialCategoryId;

  @override
  ConsumerState<DocumentFormScreen> createState() => _DocumentFormScreenState();
}

class _DocumentFormScreenState extends ConsumerState<DocumentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _tagController = TextEditingController();
  final _uuid = const Uuid();

  late DateTime _documentDate;
  late String? _selectedCategoryId;
  late List<String> _pagePaths;
  late List<String> _tags;
  bool _saving = false;
  bool _recoveredLostData = false;

  bool get _editing => widget.initialDocument != null;

  @override
  void initState() {
    super.initState();
    final document = widget.initialDocument;
    _titleController.text = document?.title ?? '';
    _notesController.text = document?.notes ?? '';
    _documentDate = document?.documentDate ?? DateTime.now();
    _selectedCategoryId = document?.categoryId ?? widget.initialCategoryId;
    _pagePaths = List<String>.from(document?.pagePaths ?? const <String>[]);
    _tags = List<String>.from(document?.tags ?? const <String>[]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recoverLostData();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _recoverLostData() async {
    if (_recoveredLostData) {
      return;
    }
    _recoveredLostData = true;

    final lostFiles = await ref.read(mediaServiceProvider).retrieveLostData();
    if (lostFiles.isEmpty || !mounted) {
      return;
    }

    await _appendCroppedFiles(lostFiles);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recovered interrupted image selection.')),
      );
    }
  }

  Future<void> _pickPages(Future<List<XFile>> Function() loader) async {
    final files = await loader();
    if (files.isEmpty || !mounted) {
      return;
    }
    await _appendCroppedFiles(files);
  }

  Future<void> _appendCroppedFiles(List<XFile> files) async {
    final mediaService = ref.read(mediaServiceProvider);
    final newPaths = <String>[];

    for (final file in files) {
      final cropped = await mediaService.cropPage(context, file);
      if (cropped != null) {
        newPaths.add(cropped);
      }
    }

    if (newPaths.isEmpty) {
      return;
    }

    setState(() {
      _pagePaths = <String>[..._pagePaths, ...newPaths];
    });
  }

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _documentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (value != null) {
      setState(() => _documentDate = value);
    }
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isEmpty || _tags.contains(tag)) {
      return;
    }
    setState(() {
      _tags = <String>[..._tags, tag];
      _tagController.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedCategoryId == null) {
      _show('Choose a category.');
      return;
    }
    if (_pagePaths.isEmpty) {
      _show('Add at least one page image.');
      return;
    }

    setState(() => _saving = true);
    final documentId = widget.initialDocument?.id ?? _uuid.v4();
    final storedMedia = await ref.read(mediaServiceProvider).persistPages(
          documentId: documentId,
          sourcePaths: _pagePaths,
        );
    final now = DateTime.now();
    final record = DocumentRecord(
      id: documentId,
      title: _titleController.text.trim(),
      categoryId: _selectedCategoryId!,
      documentDate: _documentDate,
      notes: _notesController.text.trim(),
      tags: _tags,
      pagePaths: storedMedia.pagePaths,
      thumbPaths: storedMedia.thumbPaths,
      createdAt: widget.initialDocument?.createdAt ?? now,
      updatedAt: now,
    );
    await ref.read(documentRepositoryProvider).save(record);
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  void _removePage(int index) {
    setState(() {
      _pagePaths = List<String>.from(_pagePaths)..removeAt(index);
    });
  }

  void _reorderPages(int oldIndex, int newIndex) {
    setState(() {
      final items = List<String>.from(_pagePaths);
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = items.removeAt(oldIndex);
      items.insert(newIndex, item);
      _pagePaths = items;
    });
  }

  void _show(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Edit Document' : 'Add Document'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving...' : 'Save Document'),
        ),
      ),
      body: categoriesAsync.when(
        data: (categories) {
          _selectedCategoryId ??=
              categories.isNotEmpty ? categories.first.id : null;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Pages',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: <Widget>[
                            FilledButton.icon(
                              onPressed: () => _pickPages(
                                ref.read(mediaServiceProvider).captureFromCamera,
                              ),
                              icon: const Icon(Icons.camera_alt_rounded),
                              label: const Text('Camera'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _pickPages(
                                ref.read(mediaServiceProvider).pickFromGallery,
                              ),
                              icon: const Icon(Icons.photo_library_rounded),
                              label: const Text('Gallery'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_pagePaths.isEmpty)
                          Text(
                            'No pages added yet.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                        else
                          SizedBox(
                            height: math.max(120, _pagePaths.length * 90)
                                .toDouble(),
                            child: ReorderableListView.builder(
                              itemCount: _pagePaths.length,
                              onReorder: _reorderPages,
                              itemBuilder: (context, index) {
                                final path = _pagePaths[index];
                                return Card(
                                  key: ValueKey(path),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: SizedBox(
                                        width: 58,
                                        height: 58,
                                        child: Image.file(
                                          File(path),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    title: Text('Page ${index + 1}'),
                                    subtitle: const Text('Drag to reorder'),
                                    trailing: IconButton(
                                      onPressed: () => _removePage(index),
                                      icon: const Icon(Icons.delete_outline_rounded),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: <Widget>[
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            hintText: 'For example: Washing machine invoice',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Title is required.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategoryId,
                          decoration:
                              const InputDecoration(labelText: 'Category'),
                          items: categories
                              .map(
                                (category) => DropdownMenuItem<String>(
                                  value: category.id,
                                  child: Text(category.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => _selectedCategoryId = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(20),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Document date',
                            ),
                            child: Text(formatDate(_documentDate)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _notesController,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Notes',
                            hintText: 'Optional details or context',
                          ),
                        ),
                        const SizedBox(height: 16),
                        TagEditor(
                          controller: _tagController,
                          tags: _tags,
                          onAddTag: _addTag,
                          onRemoveTag: (tag) {
                            setState(() {
                              _tags = List<String>.from(_tags)..remove(tag);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}
