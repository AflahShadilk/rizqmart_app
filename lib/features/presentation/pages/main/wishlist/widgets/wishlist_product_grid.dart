import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/entities/main/wish_list_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_event.dart';
import 'package:rizqmart/features/presentation/cubits/product_layout/product_layout_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// Saved items shown with current catalog data. Wishlist entries keep only
/// a snapshot without discounts, so price and stock come from the live
/// product; items no longer in the catalog can only be removed.
class WishlistProductGrid extends StatelessWidget {
  final List<WishListEntities> items;
  final List<ProductEntities> catalog;
  final FirebaseAuth? auth;

  const WishlistProductGrid({
    super.key,
    required this.items,
    required this.catalog,
    this.auth,
  });

  Widget _card(WishListEntities item, ProductLayout layout) {
    final productId = item.id.split('_variant_').first;
    final product = catalog.where((p) => p.id == productId).firstOrNull;
    if (product == null ||
        item.variantIndex < 0 ||
        item.variantIndex >= product.variantDetails.length) {
      return _UnavailableItem(item: item);
    }
    return RepaintBoundary(
        child: layout == ProductLayout.list
            ? ProductListTile(
                key: ValueKey('list-${item.id}'),
                product: product,
                variantIndex: item.variantIndex,
                auth: auth)
            : ProductCard(
                key: ValueKey(item.id),
                product: product,
                variantIndex: item.variantIndex,
                auth: auth));
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.watch<ProductLayoutCubit>().state;
    return LayoutBuilder(builder: (context, constraints) {
      final scale =
          (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.5);
      final width = constraints.maxWidth - AppSpacing.lg * 2;
      final minWidth = layout == ProductLayout.list ? 340.0 : 160.0;
      final columns =
          ((width + AppSpacing.md) / (minWidth * scale + AppSpacing.md))
              .floor()
              .clamp(1, 5);
      final rows = (items.length / columns).ceil();
      return ListView.separated(
        // Builds a screen ahead so images start loading before they show.
        cacheExtent: 800,
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: rows,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, row) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(columns * 2 - 1, (slot) {
            if (slot.isOdd) return const SizedBox(width: AppSpacing.md);
            final index = row * columns + slot ~/ 2;
            return Expanded(
                child: index < items.length
                    ? _card(items[index], layout)
                    : const SizedBox.shrink());
          }),
        ),
      );
    });
  }
}

class _UnavailableItem extends StatelessWidget {
  final WishListEntities item;
  const _UnavailableItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = VariantValues.of(item, item.variantIndex);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ProductImage(
            imageUrl: values.image,
            fallbackName: item.name,
            height: 120,
            borderRadius: BorderRadius.zero),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.xs),
            Text('No longer available',
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => context
                  .read<WishListBloc>()
                  .add(DeleteWishListEvent(item.id)),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove'),
            ),
          ]),
        ),
      ]),
    );
  }
}
