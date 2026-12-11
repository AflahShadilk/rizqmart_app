import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/ingredient_entity.dart';
import 'package:rizqmart/features/domain/utils/cook_tonight/ingredient_matcher.dart';

/// One AI ingredient with its suggested store product. [product] is null
/// when the store has nothing that fits or the catalog is not loaded yet.
class IngredientMatchCard extends StatelessWidget {
  final IngredientEntity ingredient;
  final ProductMatch? product;
  final bool searched;
  final bool canChange;
  final int inCart;
  final bool selected;
  final int quantity;
  final bool enabled;
  final ValueChanged<bool>? onSelected;
  final ValueChanged<int>? onQuantityChanged;
  final VoidCallback? onChange;

  const IngredientMatchCard({
    super.key,
    required this.ingredient,
    this.product,
    this.searched = false,
    this.canChange = false,
    this.inCart = 0,
    this.selected = false,
    this.quantity = 1,
    this.enabled = true,
    this.onSelected,
    this.onQuantityChanged,
    this.onChange,
  });

  /// How many more of [product] the cart can take.
  int get remaining => product == null ? 0 : product!.maxQuantity - inCart;

  bool get available => product != null && product!.inStock && remaining > 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final amount = ingredient.quantity.trim();
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ingredient.name,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            if (amount.isNotEmpty)
              Text('Recipe amount: $amount',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted)),
            if (searched) ...[
              const Divider(height: AppSpacing.xl),
              if (product == null)
                Row(children: [
                  Icon(Icons.search_off, size: 20, color: muted),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text('Not found in store',
                        style:
                            theme.textTheme.bodyMedium?.copyWith(color: muted)),
                  ),
                ])
              else
                _ProductRow(card: this),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  final IngredientMatchCard card;

  const _ProductRow({required this.card});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final match = card.product!;
    final muted = theme.colorScheme.onSurfaceVariant;
    final String? status;
    if (!match.inStock) {
      status = 'Out of stock';
    } else if (card.remaining <= 0) {
      status = 'Limit reached in cart';
    } else if (card.inCart > 0) {
      status = '${card.inCart} already in cart';
    } else {
      status = null;
    }
    final unit = match.values.unit;
    final canPick = card.available && card.enabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: card.available && card.selected,
              onChanged: canPick
                  ? (value) => card.onSelected?.call(value ?? false)
                  : null,
              semanticLabel: 'Add ${match.product.name}',
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Possible match',
                      style: theme.textTheme.labelSmall
                          ?.copyWith(color: theme.colorScheme.primary)),
                  Text(match.product.name,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                      [
                        if (unit.isNotEmpty) unit,
                        '₹${match.price.toStringAsFixed(2)}',
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                  if (status != null)
                    Text(status,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: card.available
                                ? muted
                                : theme.colorScheme.error)),
                ],
              ),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            if (card.canChange)
              TextButton(
                onPressed: card.enabled ? card.onChange : null,
                child: const Text('Change product'),
              ),
            if (canPick && card.selected)
              Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: 'Decrease ${match.product.name}',
                  onPressed: card.quantity > 1
                      ? () => card.onQuantityChanged?.call(card.quantity - 1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Semantics(
                  label: 'Quantity ${card.quantity}',
                  excludeSemantics: true,
                  child: SizedBox(
                    width: 32,
                    child: Text('${card.quantity}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium),
                  ),
                ),
                IconButton(
                  tooltip: 'Increase ${match.product.name}',
                  onPressed: card.quantity < card.remaining
                      ? () => card.onQuantityChanged?.call(card.quantity + 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ]),
          ],
        ),
      ],
    );
  }
}
