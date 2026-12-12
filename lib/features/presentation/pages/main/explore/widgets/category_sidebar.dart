import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/catalog_filter.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// Vertical category list beside the product grid. It scrolls independently
/// of the products, and selecting a category does not push a new route.
class CategorySidebar extends StatelessWidget {
  final List<CategoryOption> categories;
  final String? selected;
  final ValueChanged<String> onSelected;
  final double width;

  const CategorySidebar({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
    this.width = 92,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(right: BorderSide(color: scheme.outlineVariant)),
      ),
      child: ListView.builder(
        key: const PageStorageKey('category-sidebar'),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return _SidebarItem(
            category: category,
            selected: selected != null &&
                normaliseCategory(selected!) ==
                    normaliseCategory(category.name),
            onTap: () => onSelected(category.name),
          );
        },
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final CategoryOption category;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarItem(
      {required this.category, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${category.name}, ${category.productCount} '
          '${category.productCount == 1 ? 'product' : 'products'}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
          child: Stack(children: [
            Positioned(
              left: 0,
              top: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 4,
                decoration: BoxDecoration(
                  color: selected ? scheme.primary : Colors.transparent,
                  borderRadius:
                      const BorderRadius.horizontal(right: Radius.circular(4)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                  ),
                  child: ProductImage(
                      imageUrl: category.imageUrl,
                      fallbackName: category.name,
                      height: 44,
                      width: 44),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  category.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? scheme.primary : scheme.onSurface,
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Horizontal category chips used instead of the sidebar on narrow screens or
/// very large text, where a sidebar would leave the products unusable.
class CategoryChipBar extends StatelessWidget {
  final List<CategoryOption> categories;
  final String? selected;
  final ValueChanged<String> onSelected;

  const CategoryChipBar({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        key: const PageStorageKey('category-chips'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          children: [
            for (final category in categories)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  label: Text(category.name),
                  selected: selected != null &&
                      normaliseCategory(selected!) ==
                          normaliseCategory(category.name),
                  onSelected: (_) => onSelected(category.name),
                ),
              ),
          ],
        ),
      );
}
