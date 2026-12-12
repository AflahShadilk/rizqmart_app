import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_calculation_cubit.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/widgets/info_card.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_menu_item.dart';
import 'package:rizqmart/core/constant/support_contact.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/common/show_toast_actions.dart';

/// Answers that describe how the app actually works, and ways to reach
/// support.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static final faqs = [
    (
      'How do I place an order?',
      'Add items to your cart, open the cart and tap Checkout. Choose a '
          'delivery address, apply a coupon if you have one, then pick a '
          'payment method and confirm.'
    ),
    (
      'Which payment methods can I use?',
      'Cash on delivery, card payments processed by Stripe (including cards '
          'you have saved) and your Rizq wallet balance.'
    ),
    (
      'How much is delivery?',
      'Delivery is free when your items total more than '
          '${rupees(CheckoutCalculationCubit.freeDeliveryAbove)}. Otherwise '
          'a ${rupees(CheckoutCalculationCubit.deliveryCharge)} delivery fee '
          'is added. The fee is shown before you pay.'
    ),
    (
      'Can I cancel an order?',
      'Yes, until it is shipped. Open My orders, choose the order and tap '
          'Cancel order. Amounts paid by card or wallet are refunded to your '
          'Rizq wallet.'
    ),
    (
      'Where can I see my order status?',
      'My orders shows each order with its current status and delivery '
          'progress. You can also chat with support from the order.'
    ),
    (
      'Can I return an item?',
      'Returns are not available in the app. Contact support with your '
          'order number and we will help.'
    ),
  ];

  Future<void> _email(BuildContext context) async {
    if (!await emailSupport(subject: 'Help with RizqMart') && context.mounted) {
      showToast(context, 'No email app is available. Write to $supportEmail.',
          type: ToastType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & support')),
      body: InfoPageBody(
        children: [
          InfoCard(
            title: 'Questions',
            children: [
              for (var i = 0; i < faqs.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text(faqs[i].$1,
                      style: context.ts.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  childrenPadding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(faqs[i].$2,
                        style: context.ts.bodyMedium?.copyWith(
                            color: context.cs.onSurfaceVariant, height: 1.45)),
                  ],
                ),
              ],
            ],
          ),
          InfoCard(
            title: 'Contact us',
            children: [
              ListTile(
                leading: const TonalIcon(Icons.receipt_long_outlined),
                title: const Text('Help with an order'),
                subtitle: const Text('Open the order and chat with support'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, AppRoutes.orders),
              ),
              const Divider(height: 1, indent: 72),
              ListTile(
                leading: const TonalIcon(Icons.mail_outline),
                title: const Text('Email support'),
                subtitle: const Text(supportEmail),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => _email(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
