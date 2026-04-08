import 'package:flutter/material.dart';

import '../core/constants/category_catalog.dart';
import '../models/category_record.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    required this.category,
    required this.count,
    required this.onTap,
    super.key,
  });

  final CategoryRecord category;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = CategoryCatalog.resolveColor(category.colorKey);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                color.withOpacity(0.95),
                color.withOpacity(0.72),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.18),
                foregroundColor: Colors.white,
                child: Icon(CategoryCatalog.resolveIcon(category.iconKey)),
              ),
              const Spacer(),
              Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$count documents',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.88),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

