import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_section.dart';

/// Read-only list of the items being ordered; quantities are edited in the
/// cart, so problems point the user back there.
class CheckoutItemsSection extends StatelessWidget {
  final List<CartLine> lines;
  final VoidCallback onEditCart;

  const CheckoutItemsSection(
      {super.key, required this.lines, required this.onEditCart});

  @override
  Widget build(BuildContext context) {
    final count = lines.fold<int>(0, (sum, line) => sum + line.item.count);
    return CheckoutSection(
      title: count == 1 ? '1 item' : '$count items',
      action: TextButton(onPressed: onEditCart, child: const Text('Edit cart')),
      child: Column(
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(line.item.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.ts.bodyMedium),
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
            ),
        ],
      ),
    );
  }
}
