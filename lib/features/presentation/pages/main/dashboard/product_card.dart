import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/add_to_cart_button.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/like_button.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// Stock lines shown only when they matter; "Only N left" uses real stock.
String? productStockNote(int? stock) {
  if (stock == null) return 'Availability unavailable';
  if (stock == 0) return 'Out of stock';
  if (stock <= 5) return 'Only $stock left';
  return null;
}

void openProduct(
        BuildContext context, ShowProductEntities product, int variantIndex) =>
    Navigator.pushNamed(context, AppRoutes.productDetails,
        arguments: {'product': product, 'variantIndex': variantIndex});

/// Grid card: square photo, wishlist and offer badges over it, then name,
/// pack size, price and the add button.
class ProductCard extends StatelessWidget {
  final ShowProductEntities product;
  final int variantIndex;
  final FirebaseAuth? auth;
  const ProductCard(
      {super.key, required this.product, this.variantIndex = 0, this.auth});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = VariantValues.of(product, variantIndex);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: theme.colorScheme.outlineVariant)),
      child: InkWell(
        onTap: values.variant == null
            ? null
            : () => openProduct(context, product, variantIndex),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(fit: StackFit.expand, children: [
              ProductImage(
                  imageUrl: values.image,
                  fallbackName: product.name,
                  height: double.infinity,
                  borderRadius: BorderRadius.zero),
              if (values.hasOffer)
                Positioned(
                    left: AppSpacing.sm,
                    top: AppSpacing.sm,
                    child: OfferBadge(discount: values.discount)),
              Positioned(
                  right: AppSpacing.xs,
                  top: AppSpacing.xs,
                  child: _LikeBubble(product: product, auth: auth)),
            ]),
          ),
          Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductInfo(product: product, values: values),
                    const SizedBox(height: AppSpacing.md),
                    AddToCartButton(
                        widget: product,
                        auth: auth,
                        variantIndex: variantIndex,
                        showQuantity: true,
                        expand: true,
                        availableQuantity: values.stock,
                        enabled:
                            values.price != null && values.variant != null),
                  ])),
        ]),
      ),
    );
  }
}

/// List row: small photo on the left, details in the middle, wishlist and
/// add button on the right. Used by the list view of product collections.
class ProductListTile extends StatelessWidget {
  final ShowProductEntities product;
  final int variantIndex;
  final FirebaseAuth? auth;
  const ProductListTile(
      {super.key, required this.product, this.variantIndex = 0, this.auth});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = VariantValues.of(product, variantIndex);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: theme.colorScheme.outlineVariant)),
      child: InkWell(
        onTap: values.variant == null
            ? null
            : () => openProduct(context, product, variantIndex),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 96,
              height: 96,
              child: Stack(fit: StackFit.expand, children: [
                ProductImage(
                    imageUrl: values.image,
                    fallbackName: product.name,
                    height: 96,
                    width: 96),
                if (values.hasOffer)
                  Positioned(
                      left: AppSpacing.xs,
                      top: AppSpacing.xs,
                      child: OfferBadge(discount: values.discount)),
              ]),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductInfo(product: product, values: values),
                    const SizedBox(height: AppSpacing.sm),
                    AddToCartButton(
                        widget: product,
                        auth: auth,
                        variantIndex: variantIndex,
                        showQuantity: true,
                        availableQuantity: values.stock,
                        enabled:
                            values.price != null && values.variant != null),
                  ]),
            ),
            _LikeBubble(product: product, auth: auth),
          ]),
        ),
      ),
    );
  }
}

class OfferBadge extends StatelessWidget {
  final double discount;
  const OfferBadge({super.key, required this.discount});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
        decoration: BoxDecoration(
            color: scheme.primary, borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm, vertical: 2),
          child: Text('${discount.toStringAsFixed(0)}% off',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onPrimary, fontWeight: FontWeight.w700)),
        ));
  }
}

/// Brand, name, pack size, rating, price and stock note.
class ProductInfo extends StatelessWidget {
  final ShowProductEntities product;
  final VariantValues values;
  const ProductInfo({super.key, required this.product, required this.values});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final price = values.price;
    final stockNote = productStockNote(values.stock);
    final rated =
        product.reviewCount > 0 && product.rating > 0 && product.rating <= 5;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (product.brand.trim().isNotEmpty)
        Text(product.brand,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: muted)),
      Text(product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w600, height: 1.25)),
      const SizedBox(height: 2),
      Text(
          [
            values.unit.isEmpty ? 'Options unavailable' : values.unit,
            if (rated)
              '★ ${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
          ].join(' · '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(color: muted)),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
                price == null
                    ? 'Price unavailable'
                    : '₹${price.toStringAsFixed(2)}',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            if (values.hasOffer)
              Text('₹${values.mrp!.toStringAsFixed(2)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: muted, decoration: TextDecoration.lineThrough)),
          ]),
      if (stockNote != null)
        Text(stockNote,
            style: theme.textTheme.labelSmall?.copyWith(
                color: values.stock == null ? muted : theme.colorScheme.error)),
    ]);
  }
}

class _LikeBubble extends StatelessWidget {
  final ShowProductEntities product;
  final FirebaseAuth? auth;
  const _LikeBubble({required this.product, this.auth});

  @override
  Widget build(BuildContext context) => Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: LikeButton(
          productId: product.id,
          productName: product.name,
          brand: product.brand,
          variantDetails: product.variantDetails,
          auth: auth));
}
