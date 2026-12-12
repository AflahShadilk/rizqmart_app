import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/color_getter.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/coupon_entity.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/domain/utils/coupon/usable_coupon.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_engine.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_state.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_section.dart';

/// Applied coupon with a remove action, or an entry point to pick one.
class CheckoutCouponSection extends StatelessWidget {
  final CouponEntity? applied;
  final double discount;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const CheckoutCouponSection({
    super.key,
    required this.applied,
    required this.discount,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final coupon = applied;
    return CheckoutSection(
      step: 3,
      title: 'Offers',
      child: coupon == null
          ? ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  Icon(Icons.local_offer_outlined, color: context.cs.primary),
              title: const Text('Apply a coupon'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onPick,
            )
          : ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.check_circle, color: context.cs.success),
              title: Text('${coupon.name} applied'),
              subtitle: Text('You save ${rupees(discount)}'),
              trailing: TextButton(
                onPressed: onRemove,
                child: const Text('Remove'),
              ),
            ),
    );
  }
}

/// Lists usable coupons with their cart eligibility. Returns the picked one.
Future<CouponEntity?> showCouponSheet(
  BuildContext context, {
  required List<CartEntities> items,
  String? appliedId,
}) {
  final coupons = context.read<AvailableCouponCubit>();
  if (coupons.state is! AvailableCouponLoaded) coupons.loadCoupons();
  return showModalBottomSheet<CouponEntity>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => BlocProvider.value(
      value: coupons,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (context, controller) =>
            BlocBuilder<AvailableCouponCubit, AvailableCouponState>(
          builder: (context, state) {
            final children = <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text('Available offers',
                    style: context.ts.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ),
            ];
            if (state is AvailableCouponLoaded) {
              final now = DateTime.now();
              final usable =
                  state.coupons.where((c) => isUsableCoupon(c, now)).toList();
              if (usable.isEmpty) {
                children
                    .add(const _SheetMessage('No offers available right now.'));
              }
              for (final coupon in usable) {
                children.add(_CouponTile(
                  coupon: coupon,
                  problem: CouponEngine.validateCoupon(coupon, items),
                  applied: coupon.id == appliedId,
                ));
              }
            } else if (state is AvailableCouponError) {
              children.add(_SheetMessage('Unable to load offers.',
                  onRetry: coupons.loadCoupons));
            } else {
              children.add(const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(
                    child: CircularProgressIndicator(
                        semanticsLabel: 'Loading offers')),
              ));
            }
            return ListView(controller: controller, children: children);
          },
        ),
      ),
    ),
  );
}

class _CouponTile extends StatelessWidget {
  final CouponEntity coupon;
  final String? problem;
  final bool applied;

  const _CouponTile(
      {required this.coupon, required this.problem, required this.applied});

  @override
  Widget build(BuildContext context) {
    final eligible = problem == null;
    final details = [
      couponDiscountLabel(coupon),
      if (coupon.minOrderValue > 0)
        'Min. order ₹${coupon.minOrderValue.toStringAsFixed(0)}',
    ].join(' · ');
    return ListTile(
      enabled: eligible && !applied,
      leading: Icon(Icons.local_offer_outlined,
          color: eligible ? context.cs.primary : context.cs.outline),
      title: Text(coupon.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(details),
          if (!eligible)
            Text(problem!,
                style: context.ts.bodySmall?.copyWith(color: context.cs.error)),
        ],
      ),
      trailing: applied
          ? const Text('Applied')
          : eligible
              ? const Text('Apply')
              : null,
      onTap: () => Navigator.pop(context, coupon),
    );
  }
}

class _SheetMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const _SheetMessage(this.message, {this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
