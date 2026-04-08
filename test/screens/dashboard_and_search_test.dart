import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:docman/models/category_record.dart';
import 'package:docman/models/document_record.dart';
import 'package:docman/providers/app_providers.dart';
import 'package:docman/screens/home/home_dashboard_screen.dart';
import 'package:docman/screens/search/search_screen.dart';

import '../test_hive.dart';

void main() {
  late TestHiveStore store;

  setUp(() async {
    store = await openTestHiveStore();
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
    await store.documentBox.put(
      'doc-1',
      DocumentRecord(
        id: 'doc-1',
        title: 'Water purifier warranty',
        categoryId: 'seed-warranty',
        documentDate: DateTime(2026, 4, 8),
        notes: '',
        tags: const <String>['kitchen'],
        pagePaths: const <String>['/tmp/page.jpg'],
        thumbPaths: const <String>['/tmp/thumb.jpg'],
        createdAt: DateTime(2026, 4, 8),
        updatedAt: DateTime(2026, 4, 8),
      ),
    );
  });

  tearDown(() async {
    await store.dispose();
  });

  testWidgets('dashboard shows category and recent document', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          categoryBoxProvider.overrideWithValue(store.categoryBox),
          documentBoxProvider.overrideWithValue(store.documentBox),
        ],
        child: const MaterialApp(
          home: Scaffold(body: HomeDashboardScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Warranty Documents'), findsWidgets);
    expect(find.text('Water purifier warranty'), findsOneWidget);
  });

  testWidgets('search filters documents by title query', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          categoryBoxProvider.overrideWithValue(store.categoryBox),
          documentBoxProvider.overrideWithValue(store.documentBox),
        ],
        child: const MaterialApp(
          home: Scaffold(body: SearchScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'purifier');
    await tester.pumpAndSettle();

    expect(find.text('Water purifier warranty'), findsOneWidget);
    expect(find.text('No matching documents'), findsNothing);
  });
}
