import 'package:flutter/material.dart';

import '../../models/category_record.dart';
import 'app_constants.dart';

class CategorySeed {
  const CategorySeed({
    required this.id,
    required this.name,
    required this.colorKey,
    required this.iconKey,
  });

  final String id;
  final String name;
  final String colorKey;
  final String iconKey;
}

class CategoryCatalog {
  static const availableColorKeys = <String>[
    'slate',
    'indigo',
    'emerald',
    'amber',
    'rose',
    'teal',
    'orange',
  ];

  static const availableIconKeys = <String>[
    'receipt',
    'bolt',
    'home',
    'shield',
    'badge',
    'apartment',
    'inventory',
    'description',
  ];

  static const seededCategories = <CategorySeed>[
    CategorySeed(
      id: 'seed-electronics',
      name: 'Electronics Invoices',
      colorKey: 'indigo',
      iconKey: 'receipt',
    ),
    CategorySeed(
      id: 'seed-electricity',
      name: 'Electricity Bills',
      colorKey: 'amber',
      iconKey: 'bolt',
    ),
    CategorySeed(
      id: 'seed-maintenance',
      name: 'Maintenance Bills',
      colorKey: 'teal',
      iconKey: 'home',
    ),
    CategorySeed(
      id: 'seed-warranty',
      name: 'Warranty Documents',
      colorKey: 'emerald',
      iconKey: 'shield',
    ),
    CategorySeed(
      id: 'seed-insurance',
      name: 'Insurance Documents',
      colorKey: 'rose',
      iconKey: 'shield',
    ),
    CategorySeed(
      id: 'seed-id',
      name: 'ID Proofs',
      colorKey: 'orange',
      iconKey: 'badge',
    ),
    CategorySeed(
      id: 'seed-property',
      name: 'Property Documents',
      colorKey: 'slate',
      iconKey: 'apartment',
    ),
    CategorySeed(
      id: AppConstants.othersCategoryId,
      name: 'Others',
      colorKey: 'slate',
      iconKey: 'inventory',
    ),
  ];

  static CategoryRecord buildSeed(CategorySeed seed, DateTime now) {
    return CategoryRecord(
      id: seed.id,
      name: seed.name,
      isSeeded: true,
      colorKey: seed.colorKey,
      iconKey: seed.iconKey,
      createdAt: now,
      updatedAt: now,
    );
  }

  static const Map<String, int> _colorMap = <String, int>{
    'slate': 0xFF5E6472,
    'indigo': 0xFF3454D1,
    'emerald': 0xFF2D936C,
    'amber': 0xFFD9901A,
    'rose': 0xFFC44569,
    'teal': 0xFF0F8B8D,
    'orange': 0xFFE76F51,
  };

  static const Map<String, IconData> _iconMap = <String, IconData>{
    'receipt': Icons.receipt_long_rounded,
    'bolt': Icons.electric_bolt_rounded,
    'home': Icons.home_work_rounded,
    'shield': Icons.verified_user_rounded,
    'badge': Icons.badge_rounded,
    'apartment': Icons.apartment_rounded,
    'inventory': Icons.inventory_2_rounded,
    'description': Icons.description_rounded,
  };

  static Color resolveColor(String key) {
    return Color(_colorMap[key] ?? _colorMap['slate']!);
  }

  static IconData resolveIcon(String key) {
    return _iconMap[key] ?? Icons.description_rounded;
  }
}

