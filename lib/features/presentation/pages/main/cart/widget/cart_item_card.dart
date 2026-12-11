import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/pages/main/cart/widget/cart_quantity_counter.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// Compact cart row: image, name, unit, price, quantity, remove and any
/// stock problem that blocks checkout.
class CartItemCard extends StatelessWidget {
  final CartLine line;

  const CartItemCard({super.key, required this.line});

  Future<void> _confirmRemove(BuildContext context) async {
    final cart = context.read<CartBloc>();
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove item?'),
        content: Text('Remove ${line.item.name} from your cart?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text('Remove', style: TextStyle(color: context.cs.error))),
        ],
      ),
    );
    if (remove ?? false) cart.add(RemoveFromCartEvent(line.cartItemId));
  }

  void _openProduct(BuildContext context) {
    if (line.problem == CartLineProblem.unavailable) return;
    Navigator.pushNamed(context, AppRoutes.productDetails, arguments: {
      'product': line.item,
      'variantIndex': line.item.variantIndex,
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = line.item;
    final values = line.values;
    final problem = line.problem;
    final canChangeQuantity =
        problem == null || problem == CartLineProblem.exceedsStock;
    final lineTotal = line.lineTotal;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openProduct(context),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductImage(
                imageUrl: values.image,
                height: 72,
                width: 72,
                fallbackName: item.name,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.ts.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                        ),
                        IconButton(
                          tooltip: 'Remove ${item.name}',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _confirmRemove(context),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                    if (values.unit.isNotEmpty)
                      Text(values.unit,
                          style: context.ts.bodySmall
                              ?.copyWith(color: context.cs.onSurfaceVariant)),
                    const SizedBox(height: AppSpacing.xs),
                    _Price(line: line),
                    if (problem != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _Problem(line: line),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        CartQuantityCounter(
                          cartItemId: line.cartItemId,
                          count: item.count,
                          maxCount: line.maxQuantity,
                          enabled: canChangeQuantity,
                        ),
                        if (lineTotal != null)
                          Text(rupees(lineTotal),
                              style: context.ts.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Price extends StatelessWidget {
  final CartLine line;
  const _Price({required this.line});

  @override
  Widget build(BuildContext context) {
    final values = line.values;
    final price = values.price;
    if (price == null) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(rupees(price),
            style:
                context.ts.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        if (values.hasOffer && values.mrp != null)
          Text(rupees(values.mrp!),
              style: context.ts.bodySmall?.copyWith(
                  color: context.cs.onSurfaceVariant,
                  decoration: TextDecoration.lineThrough)),
        if (values.hasOffer)
          Text('${values.discount.toStringAsFixed(0)}% off',
              style: context.ts.labelSmall?.copyWith(
                  color: context.cs.primary, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _Problem extends StatelessWidget {
  final CartLine line;
  const _Problem({required this.line});

  @override
  Widget build(BuildContext context) {
    final stock = line.stock;
    final canReduce =
        line.problem == CartLineProblem.exceedsStock && stock != null;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 16, color: context.cs.error),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(line.problemMessage!,
                  style:
                      context.ts.bodySmall?.copyWith(color: context.cs.error)),
            ),
          ],
        ),
        if (canReduce)
          TextButton(
            onPressed: () => context.read<CartBloc>().add(
                UpdateQuantityEvent(cartItemId: line.cartItemId, count: stock)),
            child: Text('Set quantity to $stock'),
          ),
      ],
    );
  }
}
