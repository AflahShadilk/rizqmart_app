import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/cubits/product_layout/product_layout_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';

/// Products in the shopper's chosen grid or list view. When [scrollable]
/// the rows are built lazily as they scroll into view.
class ProductGrid extends StatelessWidget {
  final List<ProductEntities> products;
  final FirebaseAuth? auth;
  final bool scrollable;
  const ProductGrid(
      {super.key, required this.products, this.auth, this.scrollable = false});

  @override
  Widget build(BuildContext context) {
    final layout = context.watch<ProductLayoutCubit>().state;
    return LayoutBuilder(builder: (context, constraints) {
      final scale =
          (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.5);
      final minWidth = layout == ProductLayout.list ? 340.0 : 160.0;
      final columns =
          ((constraints.maxWidth + AppSpacing.md) / (minWidth * scale + 12))
              .floor()
              .clamp(1, 4);
      final rows = (products.length / columns).ceil();
      Widget item(ProductEntities product) => RepaintBoundary(
          child: layout == ProductLayout.list
              ? ProductListTile(
                  key: ValueKey('list-${product.id}'),
                  product: product,
                  auth: auth)
              : ProductCard(
                  key: ValueKey(product.id), product: product, auth: auth));
      Widget buildRow(int row) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(columns * 2 - 1, (slot) {
            if (slot.isOdd) return const SizedBox(width: AppSpacing.md);
            final index = row * columns + slot ~/ 2;
            return Expanded(
                child: index < products.length
                    ? item(products[index])
                    : const SizedBox.shrink());
          }));
      if (!scrollable) {
        return Column(children: [
          for (var row = 0; row < rows; row++) ...[
            if (row > 0) const SizedBox(height: AppSpacing.md),
            buildRow(row),
          ],
        ]);
      }
      return ListView.separated(
        primary: false,
        // Builds a screen ahead so images start loading before they show.
        cacheExtent: 800,
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        itemCount: rows,
        separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, row) => buildRow(row),
      );
    });
  }
}

/// Sliver version of [ProductGrid] for pages built as a [CustomScrollView]:
/// only the rows on or near the screen are built.
class SliverProductGrid extends StatelessWidget {
  final List<ProductEntities> products;
  final FirebaseAuth? auth;
  const SliverProductGrid({super.key, required this.products, this.auth});

  @override
  Widget build(BuildContext context) {
    final layout = context.watch<ProductLayoutCubit>().state;
    final scale =
        (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.5);
    final minWidth = layout == ProductLayout.list ? 340.0 : 160.0;
    return SliverLayoutBuilder(builder: (context, constraints) {
      final columns = ((constraints.crossAxisExtent + AppSpacing.md) /
              (minWidth * scale + 12))
          .floor()
          .clamp(1, 4);
      final rows = (products.length / columns).ceil();
      return SliverList.separated(
        itemCount: rows,
        separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, row) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(columns * 2 - 1, (slot) {
              if (slot.isOdd) return const SizedBox(width: AppSpacing.md);
              final index = row * columns + slot ~/ 2;
              if (index >= products.length) {
                return const Expanded(child: SizedBox.shrink());
              }
              final product = products[index];
              return Expanded(
                  child: RepaintBoundary(
                      child: layout == ProductLayout.list
                          ? ProductListTile(
                              key: ValueKey('list-${product.id}'),
                              product: product,
                              auth: auth)
                          : ProductCard(
                              key: ValueKey(product.id),
                              product: product,
                              auth: auth)));
            })),
      );
    });
  }
}
