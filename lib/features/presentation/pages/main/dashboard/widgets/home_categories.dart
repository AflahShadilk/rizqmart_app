import 'package:flutter/material.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

class HomeCategories extends StatelessWidget {
  final List<ProductEntities> products;
  const HomeCategories({super.key, required this.products});
  @override
  Widget build(BuildContext context) {
    final categories = products
        .map((p) => p.category)
        .where((category) => category.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    if (categories.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Shop by category', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories
              .map((category) => ActionChip(
                  avatar: const Icon(Icons.category_outlined, size: 18),
                  label: Text(category),
                  onPressed: () => Navigator.pushNamed(
                      context, AppRoutes.productByCategory,
                      arguments: category)))
              .toList()),
    ]);
  }
}
