import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// Horizontal row of round category shortcuts. Categories have no images of
/// their own, so each shows the photo of its first product that has one.
class HomeCategories extends StatelessWidget {
  final List<ProductEntities> products;
  const HomeCategories({super.key, required this.products});

  static const double _imageSize = 68;

  @override
  Widget build(BuildContext context) {
    final images = <String, String?>{};
    for (final product in products) {
      final category = product.category.trim();
      if (category.isEmpty) continue;
      final image = VariantValues.of(product).image;
      if (images[category] == null) {
        images[category] = (image?.trim().isNotEmpty ?? false) ? image : null;
      }
    }
    final categories = images.keys.toList()..sort();
    if (categories.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelMedium
        ?.copyWith(fontWeight: FontWeight.w600, height: 1.2);
    // Room for two label lines at the current text size.
    final labelHeight =
        MediaQuery.textScalerOf(context).scale(labelStyle?.fontSize ?? 12) *
            1.2 *
            2;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Shop by category', style: theme.textTheme.titleLarge),
      const SizedBox(height: AppSpacing.md),
      SizedBox(
        height: _imageSize + AppSpacing.sm + labelHeight + 4,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (context, index) {
            final category = categories[index];
            return SizedBox(
              width: _imageSize + 12,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                onTap: () => Navigator.pushNamed(
                    context, AppRoutes.productByCategory,
                    arguments: category),
                child: Column(children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: theme.colorScheme.outlineVariant)),
                    child: ProductImage(
                        imageUrl: images[category],
                        fallbackName: category,
                        height: _imageSize,
                        width: _imageSize,
                        borderRadius: BorderRadius.circular(_imageSize / 2)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(category,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle),
                ]),
              ),
            );
          },
        ),
      ),
    ]);
  }
}
