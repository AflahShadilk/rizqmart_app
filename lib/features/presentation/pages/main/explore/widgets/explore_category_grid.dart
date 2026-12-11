import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/catalog_filter.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

class ExploreCategoryGrid extends StatelessWidget {
  final List<CategoryOption> categories;

  const ExploreCategoryGrid({super.key, required this.categories});

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final scale =
            (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.5);
        final columns =
            ((constraints.maxWidth + AppSpacing.md) / (104 * scale + 12))
                .floor()
                .clamp(1, 6);
        final rows = (categories.length / columns).ceil();
        return Column(children: [
          for (var row = 0; row < rows; row++) ...[
            if (row > 0) const SizedBox(height: AppSpacing.md),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(columns * 2 - 1, (slot) {
                  if (slot.isOdd) return const SizedBox(width: AppSpacing.md);
                  final index = row * columns + slot ~/ 2;
                  return Expanded(
                      child: index < categories.length
                          ? _CategoryTile(category: categories[index])
                          : const SizedBox.shrink());
                }),
              ),
            ),
          ],
        ]);
      });
}

class _CategoryTile extends StatelessWidget {
  final CategoryOption category;
  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = category.productCount;
    return Semantics(
      button: true,
      label: '${category.name}, $count ${count == 1 ? 'product' : 'products'}',
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, AppRoutes.productByCategory,
              arguments: category.name),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(children: [
              ProductImage(
                  imageUrl: category.imageUrl,
                  fallbackName: category.name,
                  height: 56,
                  width: 56),
              const SizedBox(height: AppSpacing.sm),
              Text(category.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.xs),
              Text(count == 1 ? '1 product' : '$count products',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ]),
          ),
        ),
      ),
    );
  }
}
