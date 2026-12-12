import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/color_getter.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/add_to_cart_button.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/like_button.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

enum ProductCardLayout { grid, list }

/// Shared product card. Grid is the compact tile; list is a wide row with the
/// image on the left, used when the shopper picks list view.
class ProductCard extends StatelessWidget {
  final ShowProductEntities product;
  final int variantIndex;
  final FirebaseAuth? auth;
  final ProductCardLayout layout;

  /// Stock at or below this shows "Only N left" instead of nothing.
  static const int lowStockLimit = 5;

  const ProductCard(
      {super.key,
      required this.product,
      this.variantIndex = 0,
      this.auth,
      this.layout = ProductCardLayout.grid});

  @override
  Widget build(BuildContext context) {
    final values = VariantValues.of(product, variantIndex);
    void open() => Navigator.pushNamed(context, AppRoutes.productDetails,
        arguments: {'product': product, 'variantIndex': variantIndex});

    return RepaintBoundary(
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: values.variant == null ? null : open,
          child: layout == ProductCardLayout.grid
              ? _gridBody(context, values)
              : _listBody(context, values),
        ),
      ),
    );
  }

  Widget _gridBody(BuildContext context, VariantValues values) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _imageArea(context, values, height: 132),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ..._details(context, values),
            const SizedBox(height: AppSpacing.md),
            _cartButton(values),
          ]),
        ),
      ]);

  Widget _listBody(BuildContext context, VariantValues values) => Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 108,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              child: _imageArea(context, values, height: 108),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ..._details(context, values),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                      alignment: Alignment.centerRight,
                      child: _cartButton(values)),
                ]),
          ),
        ]),
      );

  Widget _imageArea(BuildContext context, VariantValues values,
      {required double height}) {
    final theme = Theme.of(context);
    return Stack(children: [
      ProductImage(
          imageUrl: values.image,
          fallbackName: product.name,
          height: height,
          borderRadius: BorderRadius.zero),
      if (values.discount > 0 && values.price != null)
        Positioned(
            left: AppSpacing.sm,
            top: AppSpacing.sm,
            child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm, vertical: 2),
                decoration: BoxDecoration(
                    color: theme.colorScheme.secondary,
                    borderRadius: BorderRadius.circular(20)),
                child: Text('${values.discount.toStringAsFixed(0)}% off',
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSecondary,
                        fontWeight: FontWeight.w700)))),
      Positioned(
          right: 0,
          top: 0,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Material(
                color: theme.colorScheme.surface.withValues(alpha: 0.9),
                shape: const CircleBorder(),
                child: LikeButton(
                    productId: product.id,
                    productName: product.name,
                    brand: product.brand,
                    variantDetails: product.variantDetails,
                    auth: auth)),
          )),
    ]);
  }

  List<Widget> _details(BuildContext context, VariantValues values) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final price = values.price;
    final stock = values.stock;
    final String? stockText = stock == null
        ? 'Availability unavailable'
        : stock == 0
            ? 'Out of stock'
            : stock <= lowStockLimit
                ? 'Only $stock left'
                : null;
    return [
      if (product.brand.trim().isNotEmpty)
        Text(product.brand.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: muted, letterSpacing: 0.6)),
      const SizedBox(height: 2),
      Text(product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w700, height: 1.25)),
      const SizedBox(height: AppSpacing.xs),
      Text(values.unit.isEmpty ? 'Options unavailable' : values.unit,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(color: muted)),
      if (product.reviewCount > 0 &&
          product.rating > 0 &&
          product.rating <= 5) ...[
        const SizedBox(height: AppSpacing.xs),
        Text('★ ${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
            style: theme.textTheme.labelSmall?.copyWith(color: muted)),
      ],
      const SizedBox(height: AppSpacing.sm),
      Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.end, children: [
        Text(
            price == null
                ? 'Price unavailable'
                : '₹${price.toStringAsFixed(2)}',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        if (values.discount > 0 && price != null)
          Text('₹${values.mrp!.toStringAsFixed(2)}',
              style: theme.textTheme.bodySmall?.copyWith(
                  color: muted, decoration: TextDecoration.lineThrough)),
      ]),
      if (stockText != null) ...[
        const SizedBox(height: 2),
        Text(stockText,
            style: theme.textTheme.labelSmall?.copyWith(
                color: stock == null
                    ? muted
                    : stock == 0
                        ? theme.colorScheme.error
                        : theme.colorScheme.warning,
                fontWeight: FontWeight.w600)),
      ],
    ];
  }

  Widget _cartButton(VariantValues values) => AddToCartButton(
      widget: product,
      auth: auth,
      variantIndex: variantIndex,
      showQuantity: true,
      availableQuantity: values.stock,
      enabled: values.price != null && values.variant != null);
}
