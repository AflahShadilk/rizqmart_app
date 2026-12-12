import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';

/// Rows of shared product cards. Rows take their natural height so large text
/// never clips prices or cart controls; the scrollable version builds rows
/// lazily.
class ProductGrid extends StatelessWidget {
  final List<ProductEntities> products;
  final FirebaseAuth? auth;
  final bool scrollable;
  final ProductCardLayout layout;
  final EdgeInsetsGeometry padding;

  const ProductGrid(
      {super.key,
      required this.products,
      this.auth,
      this.scrollable = false,
      this.layout = ProductCardLayout.grid,
      this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final textScale =
            (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.5);
        // Cards grow taller with text, so only half of the extra text size is
        // needed in width; this keeps two columns on phones with slightly
        // larger system fonts and drops to one column around 200%.
        final scale = 1 + (textScale - 1) / 2;
        final width = constraints.maxWidth - padding.horizontal;
        final cardWidth = layout == ProductCardLayout.grid ? 150 : 360;
        final columns =
            ((width + AppSpacing.md) / (cardWidth * scale + AppSpacing.md))
                .floor()
                .clamp(1, layout == ProductCardLayout.grid ? 4 : 2);
        final rows = (products.length / columns).ceil();
        Widget buildRow(int row) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(columns * 2 - 1, (slot) {
              if (slot.isOdd) return const SizedBox(width: AppSpacing.md);
              final index = row * columns + slot ~/ 2;
              return Expanded(
                  child: index < products.length
                      ? ProductCard(
                          key: ValueKey(products[index].id),
                          product: products[index],
                          layout: layout,
                          auth: auth)
                      : const SizedBox.shrink());
            }));
        if (!scrollable) {
          return Padding(
            padding: padding,
            child: Column(children: [
              for (var row = 0; row < rows; row++) ...[
                if (row > 0) const SizedBox(height: AppSpacing.md),
                buildRow(row),
              ],
            ]),
          );
        }
        return ListView.separated(
          padding: padding,
          itemCount: rows,
          // Builds a screen ahead so images start loading before they appear.
          cacheExtent: 800,
          separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, row) => buildRow(row),
        );
      });
}
