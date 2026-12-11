import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';

class CartQuantityCounter extends StatelessWidget {
  final String cartItemId;
  final int count;
  final int maxCount;
  final bool allowRemove;
  final bool enabled;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  const CartQuantityCounter(
      {super.key,
      required this.cartItemId,
      required this.count,
      this.maxCount = 20,
      this.allowRemove = false,
      this.enabled = true,
      this.onIncrement,
      this.onDecrement});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            border:
                Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
              tooltip: count <= 1 && allowRemove
                  ? 'Remove from cart'
                  : 'Decrease quantity',
              onPressed: !enabled || (count <= 1 && !allowRemove)
                  ? null
                  : onDecrement ??
                      () => context
                          .read<CartBloc>()
                          .add(DecrementQuantityEvent(cartItemId)),
              icon: const Icon(Icons.remove, size: 20)),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Semantics(
                  liveRegion: true,
                  label: 'Quantity $count',
                  child: ExcludeSemantics(
                      child: Text('$count',
                          style: Theme.of(context).textTheme.labelLarge)))),
          IconButton(
              tooltip: 'Increase quantity',
              onPressed: !enabled || count >= maxCount
                  ? null
                  : onIncrement ??
                      () => context
                          .read<CartBloc>()
                          .add(IncrementQuantityEvent(cartItemId)),
              icon: const Icon(Icons.add, size: 20)),
        ]),
      );
}
