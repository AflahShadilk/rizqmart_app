import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/color_getter.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_engine.dart';

/// Sticky cart footer with the item total, savings and the checkout action.
/// Checkout stays disabled while any row has a stock or price problem.
class CartSummaryBar extends StatelessWidget {
  final List<CartLine> lines;
  final VoidCallback onCheckout;

  const CartSummaryBar(
      {super.key, required this.lines, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    final items = [for (final line in lines) line.item];
    final subtotal = CouponEngine.calculateCartSubtotal(items);
    final savings = CouponEngine.calculateTotalMrp(items) - subtotal;
    final blocked = lines.where((line) => line.problem != null).length;

    return Material(
      color: context.cs.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                children: [
                  Text('Item total', style: context.ts.bodyMedium),
                  Text(rupees(subtotal),
                      style: context.ts.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              if (blocked > 0)
                Text(
                    blocked == 1
                        ? 'Fix 1 item to continue'
                        : 'Fix $blocked items to continue',
                    style:
                        context.ts.bodySmall?.copyWith(color: context.cs.error))
              else if (savings > 0.004)
                Text('You save ${rupees(savings)}',
                    style: context.ts.bodySmall
                        ?.copyWith(color: context.cs.success)),
              const SizedBox(height: AppSpacing.sm),
              FilledButton(
                onPressed: blocked > 0 ? null : onCheckout,
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(AppSpacing.touchTarget)),
                child: const Text('Checkout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
