import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_section.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// Read-only list of the items being ordered; quantities are edited in the
/// cart, so problems point the user back there. Long orders start collapsed.
class CheckoutItemsSection extends StatefulWidget {
  final List<CartLine> lines;
  final VoidCallback onEditCart;

  const CheckoutItemsSection(
      {super.key, required this.lines, required this.onEditCart});

  static const int collapsedCount = 3;

  @override
  State<CheckoutItemsSection> createState() => _CheckoutItemsSectionState();
}

class _CheckoutItemsSectionState extends State<CheckoutItemsSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final lines = widget.lines;
    final count = lines.fold<int>(0, (sum, line) => sum + line.item.count);
    final collapsible = lines.length > CheckoutItemsSection.collapsedCount;
    final shown = collapsible && !_expanded
        ? lines.take(CheckoutItemsSection.collapsedCount)
        : lines;
    return CheckoutSection(
      step: 2,
      title: count == 1 ? '1 item' : '$count items',
      action: TextButton(
          onPressed: widget.onEditCart, child: const Text('Edit cart')),
      child: AnimatedSize(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final line in shown) _ItemRow(line: line),
            if (collapsible)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(_expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded),
                  label: Text(_expanded
                      ? 'Show less'
                      : 'Show all ${lines.length} products'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final CartLine line;
  const _ItemRow({required this.line});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductImage(
              imageUrl: line.values.image,
              fallbackName: line.item.name,
              height: 44,
              width: 44),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.ts.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                Text(
                    [
                      if (line.values.unit.isNotEmpty) line.values.unit,
                      'Qty ${line.item.count}',
                    ].join(' · '),
                    style: context.ts.bodySmall
                        ?.copyWith(color: context.cs.onSurfaceVariant)),
                if (line.problemMessage != null)
                  Text(line.problemMessage!,
                      style: context.ts.bodySmall
                          ?.copyWith(color: context.cs.error)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (line.lineTotal != null)
            Text(rupees(line.lineTotal!),
                style: context.ts.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
