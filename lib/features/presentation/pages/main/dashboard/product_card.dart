import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/add_to_cart_button.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/like_button.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

class ProductCard extends StatelessWidget {
  final ProductEntities product;
  final FirebaseAuth? auth;
  const ProductCard({super.key, required this.product, this.auth});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variant = product.variantDetails.firstOrNull;
    final rawMrp = variant?['mrp'];
    final mrp = rawMrp is num && rawMrp.isFinite && rawMrp >= 0
        ? rawMrp.toDouble()
        : null;
    final rawDiscount = product.discount ?? 0;
    final validDiscount =
        rawDiscount.isFinite && rawDiscount >= 0 && rawDiscount <= 100;
    final discount = validDiscount ? rawDiscount : 0.0;
    final price =
        mrp == null || !validDiscount ? null : mrp * (1 - discount / 100);
    final rawQuantity = variant?['quantity'];
    final stock = rawQuantity is num && rawQuantity.isFinite && rawQuantity >= 0
        ? rawQuantity.floor()
        : null;
    final images = variant?['imageUrls'];
    final image = images is List
        ? images
            .whereType<String>()
            .where((image) => image.trim().isNotEmpty)
            .firstOrNull
        : null;
    final unit = [variant?['unitName'], variant?['unitType']]
        .where((part) => part != null && part.toString().trim().isNotEmpty)
        .join(' ');
    void open() => Navigator.pushNamed(context, AppRoutes.productDetails,
        arguments: {'product': product, 'variantIndex': 0});

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: variant == null ? null : open,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            ProductImage(
                imageUrl: image,
                fallbackName: product.name,
                height: 120,
                borderRadius: BorderRadius.zero),
            if (discount > 0 && price != null)
              Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8)),
                      child: Text('${discount.toStringAsFixed(0)}% off',
                          style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer)))),
            Positioned(
                right: 0,
                top: 0,
                child: Material(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    child: LikeButton(
                        productId: product.id,
                        productName: product.name,
                        brand: product.brand,
                        variantDetails: product.variantDetails,
                        auth: auth))),
          ]),
          Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (product.brand.trim().isNotEmpty)
                      Text(product.brand,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall),
                    const SizedBox(height: 4),
                    Text(product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(unit.isEmpty ? 'Options unavailable' : unit,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall),
                    if (product.reviewCount > 0 &&
                        product.rating > 0 &&
                        product.rating <= 5) ...[
                      const SizedBox(height: 4),
                      Text(
                          '★ ${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
                          style: theme.textTheme.labelSmall),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                              price == null
                                  ? 'Price unavailable'
                                  : '₹${price.toStringAsFixed(2)}',
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          if (discount > 0 && price != null)
                            Text('₹${mrp!.toStringAsFixed(2)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                    decoration: TextDecoration.lineThrough)),
                        ]),
                    const SizedBox(height: 4),
                    Text(
                        stock == null
                            ? 'Availability unavailable'
                            : stock == 0
                                ? 'Out of stock'
                                : 'Available',
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: stock == 0
                                ? theme.colorScheme.error
                                : theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    AddToCartButton(
                        widget: product,
                        auth: auth,
                        showQuantity: true,
                        availableQuantity: stock,
                        enabled: price != null && variant != null),
                  ])),
        ]),
      ),
    );
  }
}
