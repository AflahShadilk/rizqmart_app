import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/color_getter.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_calculation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_engine.dart';

/// Cart totals before coupons. Rows with a stock or price problem are left
/// out until they are fixed; delivery uses the checkout's own rule.
class CartBill {
  final double mrp;
  final double subtotal;
  final double deliveryFee;
  final int itemCount;
  final int blocked;

  CartBill._(
      this.mrp, this.subtotal, this.deliveryFee, this.itemCount, this.blocked);

  factory CartBill.of(List<CartLine> lines) {
    final payable = [
      for (final line in lines)
        if (line.problem == null) line.item
    ];
    final subtotal = CouponEngine.calculateCartSubtotal(payable);
    return CartBill._(
      CouponEngine.calculateTotalMrp(payable),
      subtotal,
      payable.isEmpty || subtotal > CheckoutCalculationCubit.freeDeliveryAbove
          ? 0
          : CheckoutCalculationCubit.deliveryCharge,
      payable.fold(0, (sum, item) => sum + item.count),
      lines.length - payable.length,
    );
  }

  double get savings => mrp - subtotal;
  double get total => subtotal + deliveryFee;
}

/// Price summary card shown under the cart rows.
class CartBillCard extends StatelessWidget {
  final CartBill bill;
  const CartBillCard({super.key, required this.bill});

  Widget _row(BuildContext context, String label, String value,
          {Color? color, bool strong = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Text(label,
                  style: strong
                      ? context.ts.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)
                      : context.ts.bodyMedium)),
          const SizedBox(width: AppSpacing.md),
          Text(value,
              style: (strong ? context.ts.titleMedium : context.ts.bodyMedium)
                  ?.copyWith(
                      color: color,
                      fontWeight: strong ? FontWeight.w700 : null)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final muted = context.cs.onSurfaceVariant;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: context.cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Price summary',
              style: context.ts.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          _row(context, 'Items (${bill.itemCount}) at MRP', rupees(bill.mrp)),
          if (bill.savings > 0.004)
            _row(context, 'Product discount', '−${rupees(bill.savings)}',
                color: context.cs.success),
          _row(context, 'Delivery fee',
              bill.deliveryFee == 0 ? 'Free' : rupees(bill.deliveryFee)),
          const Divider(height: AppSpacing.lg),
          _row(context, 'Total', rupees(bill.total), strong: true),
          const SizedBox(height: AppSpacing.xs),
          Text(
              'Free delivery on orders above '
              '${rupees(CheckoutCalculationCubit.freeDeliveryAbove)}. '
              'Coupons can be applied at checkout.',
              style: context.ts.bodySmall?.copyWith(color: muted)),
          if (bill.blocked > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
                bill.blocked == 1
                    ? '1 item that needs attention is not included.'
                    : '${bill.blocked} items that need attention are not included.',
                style: context.ts.bodySmall?.copyWith(color: context.cs.error)),
          ],
        ]),
      ),
    );
  }
}

/// Sticky cart footer with the total and the checkout action. Checkout
/// stays disabled while any row has a stock or price problem.
class CartSummaryBar extends StatelessWidget {
  final CartBill bill;
  final VoidCallback onCheckout;

  const CartSummaryBar(
      {super.key, required this.bill, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    final blocked = bill.blocked;
    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Total',
            style: context.ts.labelMedium
                ?.copyWith(color: context.cs.onSurfaceVariant)),
        Text(rupees(bill.total),
            style:
                context.ts.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        if (blocked > 0)
          Text(
              blocked == 1
                  ? 'Fix 1 item to continue'
                  : 'Fix $blocked items to continue',
              style: context.ts.bodySmall?.copyWith(color: context.cs.error))
        else if (bill.savings > 0.004)
          Text('You save ${rupees(bill.savings)}',
              style: context.ts.bodySmall?.copyWith(color: context.cs.success)),
      ],
    );
    final button = FilledButton(
      onPressed: blocked > 0 ? null : onCheckout,
      style: FilledButton.styleFrom(
          minimumSize: const Size(160, 52), shape: const StadiumBorder()),
      child: const Text('Checkout'),
    );

    return DecoratedBox(
      decoration: BoxDecoration(color: context.cs.surface, boxShadow: [
        BoxShadow(
            color: context.cs.shadow.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4)),
      ]),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
          child: LayoutBuilder(builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            if (constraints.maxWidth / scale < 300) {
              return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    const SizedBox(height: AppSpacing.sm),
                    button
                  ]);
            }
            return Row(children: [
              Expanded(child: info),
              const SizedBox(width: AppSpacing.md),
              button,
            ]);
          }),
        ),
      ),
    );
  }
}
