import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/product_layout/product_layout_cubit.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/catalog_filter.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';

/// Lazily built rows of shared product cards; rows take their natural height
/// so large text never clips prices or cart controls.
class FilteredProductGrid extends StatelessWidget {
  final List<CatalogItem> items;
  final FirebaseAuth? auth;
  final ScrollController? controller;
  final Key? scrollKey;
  final EdgeInsetsGeometry padding;

  const FilteredProductGrid({
    super.key,
    required this.items,
    this.auth,
    this.controller,
    this.scrollKey,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) {
    final list =
        context.watch<ProductLayoutCubit>().state == ProductLayout.list;
    return LayoutBuilder(builder: (context, constraints) {
      final scale =
          (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.5);
      final width = constraints.maxWidth - padding.horizontal;
      final columns =
          ((width + AppSpacing.md) / ((list ? 340 : 148) * scale + 12))
              .floor()
              .clamp(1, 5);
      final rows = (items.length / columns).ceil();
      return ListView.separated(
        key: scrollKey,
        controller: controller,
        padding: padding,
        // Builds a screen ahead so images start loading before they show.
        cacheExtent: 800,
        itemCount: rows,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, row) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(columns * 2 - 1, (slot) {
            if (slot.isOdd) return const SizedBox(width: AppSpacing.md);
            final index = row * columns + slot ~/ 2;
            if (index >= items.length) {
              return const Expanded(child: SizedBox.shrink());
            }
            final item = items[index];
            return Expanded(
              child: RepaintBoundary(
                child: list
                    ? ProductListTile(
                        key: ValueKey(
                            'list-${item.product.id}_${item.variantIndex}'),
                        product: item.product,
                        variantIndex: item.variantIndex,
                        auth: auth,
                      )
                    : ProductCard(
                        key:
                            ValueKey('${item.product.id}_${item.variantIndex}'),
                        product: item.product,
                        variantIndex: item.variantIndex,
                        auth: auth,
                      ),
              ),
            );
          }),
        ),
      );
    });
  }
}
