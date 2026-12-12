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
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
        // Spread − count + across the pill when a card stretches it to full
        // width; stay compact everywhere else.
        builder: (context, constraints) => Container(
            decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(24)),
            child: Row(
                mainAxisSize: constraints.hasTightWidth
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                      color: scheme.onPrimaryContainer,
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
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                          color: scheme.onPrimaryContainer,
                                          fontWeight: FontWeight.w800))))),
                  IconButton(
                      color: scheme.onPrimaryContainer,
                      tooltip: 'Increase quantity',
                      onPressed: !enabled || count >= maxCount
                          ? null
                          : onIncrement ??
                              () => context
                                  .read<CartBloc>()
                                  .add(IncrementQuantityEvent(cartItemId)),
                      icon: const Icon(Icons.add, size: 20)),
                ])));
  }
}
