import 'package:flutter/material.dart';

/// Green pill stepper `– 2 +`. At a count of 1 the minus becomes a delete
/// button. The count animates unless animations are turned off.
class QuantityStepper extends StatelessWidget {
  final double height;
  final int count;
  final bool canIncrease;
  final bool enabled;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  /// Tooltip for the decrease button while it removes the item (count 1).
  final String removeTooltip;

  const QuantityStepper(
      {super.key,
      required this.height,
      required this.count,
      required this.canIncrease,
      required this.enabled,
      required this.onIncrement,
      required this.onDecrement,
      this.removeTooltip = 'Remove from cart'});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconStyle = IconButton.styleFrom(
        foregroundColor: scheme.onPrimary,
        disabledForegroundColor: scheme.onPrimary.withValues(alpha: 0.4));
    return Container(
      height: height,
      decoration:
          ShapeDecoration(color: scheme.primary, shape: const StadiumBorder()),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(
            style: iconStyle,
            tooltip: count <= 1 ? removeTooltip : 'Decrease quantity',
            onPressed: enabled ? onDecrement : null,
            icon: Icon(count <= 1 ? Icons.delete_outline : Icons.remove_rounded,
                size: 20)),
        Flexible(
          child: Semantics(
              liveRegion: true,
              label: 'Quantity $count',
              child: ExcludeSemantics(
                  child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Text('$count',
                    key: ValueKey(count),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: scheme.onPrimary)),
              ))),
        ),
        IconButton(
            style: iconStyle,
            tooltip: 'Increase quantity',
            onPressed: canIncrease ? onIncrement : null,
            icon: const Icon(Icons.add_rounded, size: 20)),
      ]),
    );
  }
}
