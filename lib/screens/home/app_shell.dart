import 'package:flutter/material.dart';

import '../categories/category_management_screen.dart';
import '../documents/document_form_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import 'home_dashboard_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final titles = <String>['DocMan', 'Search Vault', 'Settings'];
    final bodies = <Widget>[
      const HomeDashboardScreen(),
      const SearchScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        actions: _index == 0
            ? <Widget>[
                IconButton(
                  tooltip: 'Manage categories',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CategoryManagementScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.tune_rounded),
                ),
              ]
            : null,
      ),
      body: IndexedStack(
        index: _index,
        children: bodies,
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DocumentFormScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add_a_photo_rounded),
              label: const Text('Add Document'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          setState(() => _index = index);
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

