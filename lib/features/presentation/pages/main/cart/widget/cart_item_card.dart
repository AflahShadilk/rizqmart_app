import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/quantity_stepper.dart';
import 'package:rizqmart/features/presentation/widgets/common/status_chip.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// Cart row: photo, name, pack, price, any stock problem, line total and a
/// stepper. Swipe left, or press minus at a quantity of 1, to remove it.
class CartItemCard extends StatelessWidget {
  final CartLine line;
  final VoidCallback onRemove;

  const CartItemCard({super.key, required this.line, required this.onRemove});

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
    // Rows with a problem are left out of the bill, so no line total.
    final lineTotal = problem == null ? line.lineTotal : null;
    final radius = BorderRadius.circular(AppSpacing.cardRadius);
    final removeLabel = 'Remove ${item.name}';

    return Dismissible(
      key: ValueKey('dismiss-${line.cartItemId}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: DecoratedBox(
        decoration: BoxDecoration(
            color: context.cs.errorContainer, borderRadius: radius),
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xl),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.delete_outline, color: context.cs.onErrorContainer),
              const SizedBox(width: AppSpacing.sm),
              Text('Remove',
                  style: context.ts.labelLarge
                      ?.copyWith(color: context.cs.onErrorContainer)),
            ]),
          ),
        ),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: context.cs.outlineVariant)),
        child: InkWell(
          onTap: () => _openProduct(context),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductImage(
                  imageUrl: values.image,
                  height: 80,
                  width: 80,
                  fallbackName: item.name,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.ts.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      if (values.unit.isNotEmpty)
                        Text(values.unit,
                            style: context.ts.bodySmall
                                ?.copyWith(color: context.cs.onSurfaceVariant)),
                      const SizedBox(height: AppSpacing.xs),
                      _Price(line: line),
                      if (problem != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _Problem(line: line),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              if (lineTotal != null)
                                Text(rupees(lineTotal),
                                    style: context.ts.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold)),
                              if (canChangeQuantity)
                                SizedBox(
                                  width: 120,
                                  child: QuantityStepper(
                                    height: 40,
                                    count: item.count,
                                    canIncrease: item.count < line.maxQuantity,
                                    enabled: true,
                                    removeTooltip: removeLabel,
                                    onIncrement: () => context
                                        .read<CartBloc>()
                                        .add(IncrementQuantityEvent(
                                            line.cartItemId)),
                                    onDecrement: item.count <= 1
                                        ? onRemove
                                        : () => context.read<CartBloc>().add(
                                            DecrementQuantityEvent(
                                                line.cartItemId)),
                                  ),
                                )
                              else
                                Tooltip(
                                  message: removeLabel,
                                  child: OutlinedButton.icon(
                                    onPressed: onRemove,
                                    icon: const Icon(Icons.delete_outline),
                                    label: const Text('Remove'),
                                  ),
                                ),
                            ],
                          )),
                    ],
                  ),
                ),
              ],
            ),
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
        StatusChip(
            label: line.problemMessage!,
            tone: StatusTone.error,
            icon: Icons.error_outline),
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
