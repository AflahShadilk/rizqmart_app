import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/color_getter.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_calculation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_calculation_state.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_section.dart';

/// Bill breakdown taken straight from [CheckoutCalculationState].
class CheckoutBillSection extends StatelessWidget {
  final CheckoutCalculationState totals;

  const CheckoutBillSection({super.key, required this.totals});

  @override
  Widget build(BuildContext context) {
    final freeAbove =
        CheckoutCalculationCubit.freeDeliveryAbove.toStringAsFixed(0);
    return CheckoutSection(
      step: 5,
      title: 'Bill details',
      child: Column(
        children: [
          _BillRow(label: 'Item total (MRP)', value: rupees(totals.totalMrp)),
          if (totals.totalSavings > 0.004)
            _BillRow(
                label: 'Product discount',
                value: '-${rupees(totals.totalSavings)}',
                saving: true),
          if (totals.couponDiscount > 0)
            _BillRow(
                label: 'Coupon (${totals.couponName ?? 'applied'})',
                value: '-${rupees(totals.couponDiscount)}',
                saving: true),
          _BillRow(
              label: 'Delivery fee',
              value: totals.deliveryFee == 0
                  ? 'Free'
                  : rupees(totals.deliveryFee)),
          if (totals.deliveryFee > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('Free delivery on orders above ₹$freeAbove',
                  style: context.ts.bodySmall
                      ?.copyWith(color: context.cs.onSurfaceVariant)),
            ),
          const Divider(height: AppSpacing.xl),
          _BillRow(
              label: 'To pay', value: rupees(totals.totalCost), total: true),
        ],
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;
  final bool saving;
  final bool total;

  const _BillRow(
      {required this.label,
      required this.value,
      this.saving = false,
      this.total = false});

  @override
  Widget build(BuildContext context) {
    final style = total
        ? context.ts.titleMedium?.copyWith(fontWeight: FontWeight.bold)
        : context.ts.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: AppSpacing.sm),
          Text(value,
              style:
                  saving ? style?.copyWith(color: context.cs.success) : style),
        ],
      ),
    );
  }
}
